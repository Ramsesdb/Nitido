import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/app/settings/widgets/settings_section.dart';
import 'package:nitido/core/database/backup/backup_folder.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/presentation/animations/animated_expanded.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/styles/big_button_style.dart';
import 'package:nitido/core/presentation/widgets/persistent_footer_button.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_sheet_modal.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/database/backup/backup_database_service.dart';

enum _ExportFormats { csv, db }

class ExportDataPage extends StatefulWidget {
  const ExportDataPage({super.key});

  @override
  State<ExportDataPage> createState() => _ExportDataPageState();
}

class _ExportDataPageState extends State<ExportDataPage> {
  _ExportFormats selectedExportFormat = _ExportFormats.db;

  TransactionFilterSet filters = const TransactionFilterSet();

  bool _isDownloading = false;
  bool _isSharing = false;

  void _showErrorSnackBar(String error) {
    NitidoSnackbar.error(SnackbarParams.fromError(error));
  }

  /// The exported file has everything, also the hidden accounts. Asked before
  /// choosing the folder, because that locks the app again.
  Future<bool> _canExport() async =>
      !HiddenModeService.instance.isLocked || await showUnlockPinModal(context);

  Future<File> _generateExportFile(String directoryPath) async {
    if (selectedExportFormat == _ExportFormats.db) {
      final dbFile = await BackupDatabaseService().exportDatabaseFile(
        directoryPath,
      );

      return dbFile;
    } else {
      final transactions = await TransactionService.instance
          .getTransactions(filters: filters)
          .first;

      final csvFile = await BackupDatabaseService().exportSpreadsheet(
        directoryPath,
        transactions,
      );

      return csvFile;
    }
  }

  Future<void> _shareFile() async {
    if (_isSharing) return; // Prevent multiple concurrent operations
    if (!await _canExport() || !mounted) return;

    setState(() {
      _isSharing = true;
    });

    try {
      await _shareExport();
    } catch (err) {
      _showErrorSnackBar('$err');
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  Future<void> downloadFile() async {
    if (_isDownloading) return; // Prevent multiple concurrent operations
    if (!await _canExport() || !mounted) return;

    setState(() {
      _isDownloading = true;
    });

    try {
      String? location;

      try {
        location = await BackupFolder.pick(remember: false);
      } catch (e) {
        if (Platform.isAndroid) rethrow;

        // Platform doesn't support directory picker,
        // use documents directory as fallback
        location = (await getApplicationDocumentsDirectory()).path;
      }

      if (location == null) {
        NitidoSnackbar.info(SnackbarParams(t.backup.no_directory_selected));
        return;
      }

      await _saveIn(BackupFolder(location));
    } catch (err) {
      _showErrorSnackBar('$err');
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  /// Copies the export to [folder]. In Android it can only be written through
  /// the Storage Access Framework. If it can not, it is shared instead.
  Future<void> _saveIn(BackupFolder folder) => _withExportFile((file) async {
    final BackupFile saved;
    try {
      saved = await folder.write(
        file,
        path.basename(file.path),
        mimeType: _mimeType,
      );
    } on Exception catch (e) {
      // No permission or no space left, a `PlatformException` in Android
      Logger.printDebug('Can not save the export: $e');
      NitidoSnackbar.error(SnackbarParams(t.backup.export.save_failed));
      await _share(file);
      return;
    }

    if (saved.size != await file.length()) {
      // It must not look like a copy of the data
      await folder.delete(saved);
      _showErrorSnackBar(t.backup.auto.errors.incomplete);
      return;
    }

    NitidoSnackbar.success(
      SnackbarParams(t.backup.export.success(x: await folder.displayName())),
    );
    await _recordBackup();
  });

  /// Exports to a temporary file and shares it.
  Future<void> _shareExport() => _withExportFile(_share);

  Future<void> _share(File file) async {
    final title = selectedExportFormat == _ExportFormats.csv
        ? t.backup.export.transactions
        : t.backup.export.all;

    final result = await SharePlus.instance.share(
      ShareParams(
        title: title,
        subject: title,
        files: [XFile(file.path, mimeType: _mimeType)],
      ),
    );

    if (result.status == ShareResultStatus.success) await _recordBackup();
  }

  String get _mimeType => selectedExportFormat == _ExportFormats.csv
      ? 'text/csv'
      : 'application/zip';

  /// Calls [action] with the exported file, that is deleted afterwards: it has
  /// all the data of the user.
  Future<void> _withExportFile(Future<void> Function(File file) action) async {
    final directory = await getTemporaryDirectory();
    final file = await _generateExportFile(directory.path);

    try {
      await action(file);
    } finally {
      await file.delete();
    }
  }

  /// The complete exports count as a backup for the reminder of the dashboard
  Future<void> _recordBackup() async {
    if (selectedExportFormat == _ExportFormats.db) {
      await BackupDatabaseService().recordBackupDone();
    }
  }

  Widget buttonLoadingIndicator() {
    return const SizedBox(
      width: 16,
      height: 16,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final isDownloadingOrSharing = _isDownloading || _isSharing;
    final footerButtons = [
      Row(
        children: [
          Flexible(
            child: PersistentFooterButton(
              child: FilledButton.icon(
                icon: _isDownloading
                    ? buttonLoadingIndicator()
                    : const Icon(Icons.download_rounded),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(t.ui_actions.download),
                ),
                style: getBigButtonStyle(context),
                onPressed: isDownloadingOrSharing ? null : () => downloadFile(),
              ),
            ),
          ),
          Flexible(
            child: PersistentFooterButton(
              child: FilledButton.icon(
                icon: _isSharing
                    ? buttonLoadingIndicator()
                    : const Icon(Icons.share_rounded),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(t.ui_actions.share),
                ),
                style: getBigButtonStyle(context),
                onPressed: isDownloadingOrSharing ? null : () => _shareFile(),
              ),
            ),
          ),
        ],
      ),
    ];

    return PageFramework(
      title: t.backup.export.title,
      persistentFooterButtons: footerButtons,
      body: SettingsPageBody(
        children: [
          SettingsSection(
            title: t.backup.export.type_of_export,
            children: [
              RadioGroup(
                onChanged: (v) {
                  if (v == null) return;

                  selectedExportFormat = v;

                  if (selectedExportFormat == _ExportFormats.db) {
                    filters = const TransactionFilterSet();
                  }

                  setState(() {});
                },
                groupValue: selectedExportFormat,
                child: Column(
                  children: [
                    RadioListTile(
                      value: _ExportFormats.db,
                      secondary: const Icon(Icons.security),
                      title: Text(t.backup.export.all),
                      subtitle: Text(t.backup.export.all_descr),
                    ),
                    RadioListTile(
                      value: _ExportFormats.csv,
                      secondary: const Icon(Icons.format_quote_rounded),
                      title: Text(t.backup.export.transactions),
                      subtitle: Text(t.backup.export.transactions_descr),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AnimatedExpanded(
            expand: selectedExportFormat == _ExportFormats.csv,
            child: SettingsSection(
              title: t.backup.export.other_options,
              children: [
                ListTile(
                  leading: Builder(
                    builder: (context) {
                      final icon = const Icon(Icons.filter_alt_outlined);

                      if (!filters.hasFilter) {
                        return icon;
                      }

                      return Badge(child: icon);
                    },
                  ),
                  title: Text(t.home.filter_transactions),
                  subtitle: StreamBuilder(
                    stream: HiddenModeService.instance
                        .applyTo(filters)
                        .switchMap(
                          (visibleFilters) => TransactionService.instance
                              .countTransactions(filters: visibleFilters),
                        ),
                    builder: (context, asyncSnapshot) {
                      final count = asyncSnapshot.data;

                      return Text(
                        !filters.hasFilter
                            ? t.transaction.list.all
                            : count == null
                            ? '…'
                            : t.backup.export.transactions_to_export(n: count),
                      );
                    },
                  ),
                  onTap: () {
                    openFilterSheetModal(
                      context,
                      FilterSheetModal(preselectedFilter: filters),
                    ).then((newFilters) {
                      if (newFilters != null) {
                        setState(() {
                          filters = newFilters;
                        });
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
