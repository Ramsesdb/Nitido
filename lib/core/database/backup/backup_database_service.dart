import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart'
    show onGlobalAppStateRefresh;
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

class BackupDatabaseService {
  AppDB db = AppDB.instance;

  File createAndReturnFile({
    required String exportPath,
    required String fileName,
  }) {
    String downloadPath = path.join(exportPath, fileName);

    File downloadFile = File(downloadPath);

    if (!downloadFile.existsSync()) {
      downloadFile.createSync(recursive: true);
    }

    return downloadFile;
  }

  Future<File> exportDatabaseFile(String exportPath) async {
    List<int> dbFileInBytes = await getDbFileInBytes();

    final file = createAndReturnFile(
      exportPath: exportPath,
      fileName:
          "nitido-${DateFormat('yyyyMMdd-Hms').format(DateTime.now())}.db",
    );

    return file.writeAsBytes(dbFileInBytes, mode: FileMode.write);
  }

  Future<Uint8List> getDbFileInBytes() async {
    // The database file alone may lack the last changes, as SQLite writes them
    // first to another one (the WAL). This puts everything in a single file.
    final tempDir = await (await getTemporaryDirectory()).createTemp('export_');

    try {
      final copy = File(path.join(tempDir.path, 'database.db'));
      await db.customStatement('VACUUM INTO ?', [copy.path]);

      return await copy.readAsBytes();
    } finally {
      await tempDir.delete(recursive: true);
    }
  }

  String createCsvFromTransactions(List<MoneyTransaction> data) {
    // UTF-8 BOM for Excel compatibility with accented chars
    const bom = '\uFEFF';

    final headers = [
      'Fecha',
      'Donante / Nota',
      'Categoría',
      'Tipo',
      'Monto',
      'Moneda',
      'Cuenta',
      'Título',
    ];

    final rows = <List<dynamic>>[];
    rows.add(headers);

    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    for (final tx in data) {
      final categoryName = tx.category?.name ?? '';
      final parentCategoryName = tx.category?.parentCategory?.name;
      final fullCategory = parentCategoryName != null
          ? '$parentCategoryName > $categoryName'
          : categoryName;

      // Sign the amount: positive for income, negative for expense
      final isExpense = tx.type == TransactionType.expense;
      final signedValue = isExpense ? -tx.value.abs() : tx.value.abs();

      // Human-readable type
      String typeLabel;
      switch (tx.type) {
        case TransactionType.income:
          typeLabel = 'Ingreso';
          break;
        case TransactionType.expense:
          typeLabel = 'Gasto';
          break;
        default:
          typeLabel = 'Transferencia';
      }

      rows.add([
        dateFormatter.format(tx.date),
        tx.notes ?? '',
        fullCategory,
        typeLabel,
        signedValue.toStringAsFixed(2),
        tx.account.currencyId,
        tx.account.name,
        tx.title ?? '',
      ]);
    }

    // Use semicolon separator for Latin American Excel locales
    return bom + const ListToCsvConverter(fieldDelimiter: ';').convert(rows);
  }

  Future<File> exportSpreadsheet(
    String exportPath,
    List<MoneyTransaction> data,
  ) async {
    final csvData = createCsvFromTransactions(data);

    final file = createAndReturnFile(
      exportPath: exportPath,
      fileName:
          "nitido_Report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv",
    );

    return file.writeAsString(
      csvData,
      mode: FileMode.writeOnly,
      encoding: const Utf8Codec(),
    );
  }

  Future<bool> importDatabase() async {
    FilePickerResult? result;

    try {
      result = await FilePicker.platform.pickFiles(
        type: Platform.isWindows ? FileType.custom : FileType.any,
        allowedExtensions: Platform.isWindows ? ['db'] : null,
        allowMultiple: false,
      );
    } catch (e) {
      throw Exception(e.toString());
    }

    if (result != null) {
      final selectedPath = result.files.single.path!;

      // Keep a copy of the current database, in case we have to go back to it
      final dbPath = await db.databasePath;
      final previousDB = sqlite.sqlite3.openInMemory();
      // Outside the try: if this fails, there is nothing valid to go back to
      await _withDatabaseFile(dbPath, (current) => _copy(current, previousDB));

      try {
        await _withDatabaseFile(
          selectedPath,
          (selected) =>
              _withDatabaseFile(dbPath, (current) => _copy(selected, current)),
        );

        final dbVersion = int.parse(
          (await AppDataService.instance
              .getAppDataItem(AppDataKey.dbVersion)
              .first)!,
        );

        if (dbVersion < db.schemaVersion) {
          await db.migrateDB(dbVersion, db.schemaVersion);
        }

        await _reloadCachedState();
        db.markTablesUpdated(db.allTables);
      } catch (e) {
        // Reset the DB as it was
        await _withDatabaseFile(
          dbPath,
          (current) => _copy(previousDB, current),
        );
        await _reloadCachedState();
        db.markTablesUpdated(db.allTables);

        Logger.printDebug('Error\n: $e');

        throw Exception('The database is invalid or could not be readed');
      } finally {
        previousDB.dispose();
      }

      onGlobalAppStateRefresh?.call();

      return true;
    }

    return false;
  }

  /// Replaces the content of [to] with the content of [from].
  ///
  /// This goes through SQLite instead of overwriting the file: the app keeps
  /// the database open, and with the file replaced under it, it would keep
  /// reading (and writing back) pages of the old one.
  Future<void> _copy(sqlite.Database from, sqlite.Database to) =>
      from.backup(to, nPage: -1).drain<void>();

  Future<void> _withDatabaseFile(
    String filePath,
    Future<void> Function(sqlite.Database database) action,
  ) async {
    final database = sqlite.sqlite3.open(
      filePath,
      mode: sqlite.OpenMode.readWrite,
    );

    try {
      database.execute('PRAGMA busy_timeout = 5000;');
      await action(database);
    } finally {
      database.dispose();
    }
  }

  /// Reloads the in-memory settings and app data, which otherwise would still
  /// belong to the replaced database.
  Future<void> _reloadCachedState() async {
    await UserSettingService.instance.initializeGlobalStateMap();
    await AppDataService.instance.initializeGlobalStateMap();
  }

  Future<File?> readFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      return File(result.files.single.path!);
    }

    return null;
  }

  Future<List<List<dynamic>>> processCsv(String csvData) async {
    return const CsvToListConverter().convert(csvData, eol: '\n');
  }
}
