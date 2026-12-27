import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/shared/key_value_pair.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart';

/// The keys of the avalaible settings of the app
enum AppDataKey {
  dbVersion,
  introSeen,
  lastExportDate,
  onboarded,

  /// What has already been read from Binance. See `BinanceSyncState`.
  binanceSync,

  /// Written by the previous versions every time that they downloaded the data
  /// of the cloud, in milliseconds of the clock of the phone.
  lastPullAt,

  // The rest is only for the synchronization. Do not read them from
  // [appStateData]: they can be out of date there. See `SyncStore`.

  /// The uid of the account that the data of this device belongs to.
  syncOwner,

  /// Until which document of each collection this device has downloaded.
  syncCursors,

  /// `device:number`, where the number grows in each synchronization. It tells
  /// if the database has been replaced by a backup.
  syncSerial,

  /// Milliseconds since the epoch.
  syncLastSuccess,

  /// It only exists while the changes of the cloud are being saved. The
  /// triggers of `tables.drift` look for it.
  syncApplying,

  /// Date of the last automatic copy, as ISO 8601
  autoBackupLastDate,

  /// An `AutoBackupError`, if the last automatic copy failed
  autoBackupLastError,

  /// Number of transactions in the last copy that the user has, for the
  /// reminder of the dashboard
  lastBackupTransactionCount,

  /// The reminder of the dashboard is hidden until this date, as ISO 8601
  backupReminderSnoozedUntil,

  /// Names of the automatic copies that this installation saved and has not
  /// deleted, one per line, from the oldest to the newest. Only these are
  /// rotated.
  autoBackupSavedCopies,

  /// The newest of those copies that has all the files attached to the data
  autoBackupCompleteCopy,

  /// What the user asked the auto-import to stop proposing. See
  /// `LearnedChoices`.
  forgottenChoices,

  /// The period shown in the dashboard, see `DatePeriod.toJson`. It is not
  /// synchronized.
  lastDashboardDatePeriod,

  /// What the user tells their AI about. See `AiChoices`.
  aiPasteChoices,

  /// It comes with the data of a restore, and goes when the restore ends: if the
  /// app is closed meanwhile, the next start knows that the data was replaced.
  /// '1' while the changes of a backup older than the cloud have to be
  /// forgotten.
  unfinishedRestore,

  /// '1' while the synchronization is off because a restore turned it off, so
  /// undoing it turns it on again. It goes if the user decides about it.
  syncOffByRestore,
}

final Map<AppDataKey, String?> appStateData = {};

class AppDataService extends KeyValueService<AppDataKey, AppData, AppDataData> {
  AppDataService._(AppDB db)
    : super(
        db: db,
        table: db.appData,
        globalStateMap: appStateData,
        rowToKeyPairInstance: (row) => KeyValuePairInDB.fromAppData(row),
        toDbRow: (x) => x.toAppDataItem(),
      );

  static final AppDataService _instance = AppDataService._(AppDB.instance);
  static AppDataService get instance => _instance;

  Stream<String?> getAppDataItem(AppDataKey appDataKey) {
    return (db.select(db.appData)
          ..where((tbl) => tbl.appDataKey.equalsValue(appDataKey)))
        .map((e) => e.appDataValue)
        .watchSingleOrNull();
  }
}
