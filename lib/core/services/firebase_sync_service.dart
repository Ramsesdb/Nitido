import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart' hide Table;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart'
    show onGlobalAppStateRefresh;
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/firestore_cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/legacy_credentials.dart';
import 'package:nitido/core/services/firebase_sync/sync_engine.dart';
import 'package:nitido/core/services/firebase_sync/sync_result.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:nitido/core/services/firebase_sync/sync_result.dart';

/// Keeps the data of the user in the cloud, to have it in several devices.
///
/// It is on for whoever signs in, unless [SettingKey.firebaseSyncEnabled] is
/// '0'. Without a session, nothing leaves the device.
///
/// The database notes down every change by itself (see `syncPending` in
/// `tables.drift`), so the rest of the app does not have to call this class
/// after writing. Only the main process uses it.
///
/// The operations run one after another and never throw: read their
/// [SyncResult].
class FirebaseSyncService with WidgetsBindingObserver {
  FirebaseSyncService._()
    : _db = AppDB.instance,
      _readUid = _uidOfSession,
      _isAvailable = (() => Firebase.apps.isNotEmpty),
      _closeSession = (() => FirebaseAuth.instance.signOut()),
      _openCloud = ((uid) =>
          FirestoreCloudStore(FirebaseFirestore.instance, uid)),
      _onLegacyCredentials = _saveLegacyCredentials,
      _onSettingsChanged = _applySettings,
      _preferencesPrefix = '';

  /// Each [device] has its own preferences.
  @visibleForTesting
  FirebaseSyncService.forTesting(
    this._db, {
    required String device,
    required String? Function() uid,
    bool Function() isAvailable = _always,
    required Future<void> Function() signOut,
    required CloudStore Function(String uid) openCloud,
    bool isMainDevice = false,
  }) : _preferencesPrefix = '$device.',
       _readUid = uid,
       _isAvailable = isAvailable,
       _closeSession = signOut,
       _openCloud = openCloud,
       _onLegacyCredentials = isMainDevice
           ? _saveLegacyCredentials
           : ((_, _, {required hadHiddenMode}) async {}),
       _onSettingsChanged = isMainDevice ? _applySettings : ((_) {});

  static final FirebaseSyncService instance = FirebaseSyncService._();

  final AppDB _db;
  final String _preferencesPrefix;
  final String? Function() _readUid;
  final bool Function() _isAvailable;
  final Future<void> Function() _closeSession;
  final CloudStore Function(String uid) _openCloud;
  final Future<void> Function(
    Json credentials,
    String uid, {
    required bool hadHiddenMode,
  })
  _onLegacyCredentials;
  final void Function(Map<SettingKey, String?> settings) _onSettingsChanged;

  late final SyncStore _store = SyncStore(_db);

  final _status = BehaviorSubject.seeded((
    isRunning: false,
    lastResult: null as SyncResult?,
  ));

  // --------------------------------- Session ---------------------------------

  /// Whether Firebase could be initialized, so there can be a session.
  bool get isFirebaseAvailable => _isAvailable();

  static bool _always() => true;

  static User? get _user =>
      Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser;

  static String? _uidOfSession() => _user?.uid;

  String? get currentUserId => _readUid();

  String? get currentUserEmail => _user?.email;

  Future<void> signOut() async {
    await _enqueue(_claimAfterUpdate);
    await _closeSession();
  }

  /// Turns the synchronization on or off. The one who turns it on becomes the
  /// owner of the data, if it did not have any.
  Future<void> setSyncEnabled(bool enabled) async {
    await _forgetSyncOffByRestore();
    await UserSettingService.instance.setItem(
      SettingKey.firebaseSyncEnabled,
      enabled ? '1' : '0',
    );

    if (!enabled) return;

    if (await ownerUid == null) await claimOwnership();
    start();
  }

  /// The user has decided about the synchronization: undoing a restore leaves
  /// it as it is.
  Future<void> _forgetSyncOffByRestore() =>
      AppDataService.instance.setItem(AppDataKey.syncOffByRestore, null);

  // -------------------------------- Ownership --------------------------------

  /// The uid of the account that the data of this device belongs to, or `null`
  /// if it was written without a session or nobody knows.
  Future<String?> get ownerUid async {
    final owner = await _store.read(AppDataKey.syncOwner);
    return owner == SyncStore.unknownOwner ? null : owner;
  }

  /// The databases of the previous versions do not say who their owner is. It
  /// can only be the user that was already signed in when the app was updated.
  ///
  /// If Firebase could not start we do not know if there is a session, so it is
  /// left for the next time. A restored backup could be from anybody.
  Future<void> _claimAfterUpdate() async {
    if (!isFirebaseAvailable) return;

    if (await _store.read(AppDataKey.syncOwner) == SyncStore.unknownOwner &&
        !await _isRestoredBackup()) {
      await _store.save(AppDataKey.syncOwner, currentUserId);
    }
  }

  /// The data of this device becomes of the account of the session. It will be
  /// mixed with what that account has in the cloud.
  ///
  /// If it was from another account, ask the user before. Returns `false` if
  /// there is no session.
  ///
  /// With [joinsBackup], if the data without an owner comes from a backup, the
  /// user is not asked again about what to do with the cloud.
  Future<bool> claimOwnership({bool joinsBackup = false}) => _enqueue(() async {
    final uid = currentUserId;
    if (uid == null) return false;

    final owner = await ownerUid;
    if (owner == uid) return true;

    await _db.transaction(() async {
      if (await _store.read(AppDataKey.syncOwner) == null) {
        // The previous versions saved it even without a session, but this
        // device has never had anything of this account
        await _store.save(AppDataKey.lastPullAt, null);
      }
      // The changes that are waiting are for the cloud of the other account
      if (owner != null) await _store.reset();
      await _store.save(AppDataKey.syncOwner, uid);
    });
    if (owner != null || joinsBackup) await _forgetSerial();

    return true;
  });

  /// Deletes the data of this device, but not the one of the cloud. Use it when
  /// signing out, or before using the device with another account.
  ///
  /// [deleteEverything] has to delete the rows. If they were deleted without
  /// this method, the next synchronization would delete them from the cloud.
  Future<void> forgetLocalData(Future<void> Function() deleteEverything) =>
      _enqueue(() async {
        await _store.withoutTracking(() async {
          await deleteEverything();
          await _store.reset();
        });
        await _forgetSerial();
      });

  /// Runs [action], that replaces the data of this device, when nothing is
  /// being synchronized, and nothing starts until it ends: what was downloaded
  /// for the old data would be applied to the new one.
  Future<T> withoutSyncing<T>(Future<T> Function() action) => _enqueue(action);

  /// Whether nothing is synchronized until the user chooses between the data of
  /// this device and the one of the cloud, that may replace it.
  Future<bool> isWaitingForChoice() async {
    if (currentUserId == null) return false;

    final obstacle = await _findObstacle();
    return obstacle == SyncStatus.notOwner ||
        obstacle == SyncStatus.restoredBackup;
  }

  // ----------------------------- Synchronization -----------------------------

  Stream<SyncState> watchState() => Rx.combineLatest3(
    _status,
    _store.watchPendingCount(),
    (_db.select(_db.appData)..where(
          (row) => row.appDataKey.equalsValue(AppDataKey.syncLastSuccess),
        ))
        .watchSingleOrNull(),
    (status, pending, lastSuccess) => SyncState(
      isRunning: status.isRunning,
      lastResult: status.lastResult,
      pending: pending,
      lastSuccess: switch (int.tryParse(lastSuccess?.appDataValue ?? '')) {
        final int date => DateTime.fromMillisecondsSinceEpoch(date),
        null => null,
      },
    ),
  );

  /// Downloads what other devices have changed, and uploads what this one has.
  Future<SyncResult> syncNow() => _sync((engine) => engine.download());

  /// Same as [syncNow], but compares everything again. What is different in
  /// this device since the last synchronization goes up. It does not choose for
  /// the user what to do with a restored backup.
  Future<SyncResult> uploadEverything() =>
      _sync((engine) => engine.download(everything: true));

  /// Brings everything from the cloud again, over what this device has. Only
  /// the changes that were not uploaded yet are kept: after restoring an older
  /// backup, the ones made since then.
  Future<SyncResult> downloadEverything() => _sync(
    (engine) =>
        engine.download(everything: true, preference: SyncPreference.cloud),
    acceptsRestoredBackup: true,
  );

  /// Leaves the cloud exactly like this device, deleting whatever is not here.
  /// It is for after restoring a backup, and the user has to confirm it.
  ///
  /// The data becomes of the account of the session.
  Future<SyncResult> replaceCloudWithLocal() => _sync(
    (engine) async {
      await engine.prepareReplacement();
      return 0;
    },
    acceptsRestoredBackup: true,
    acceptsAnyOwner: true,
  );

  /// Whether the account of the session has data in the cloud. It does not
  /// change anything, neither here nor there.
  Future<CloudContent> peekCloud() => _enqueue(() async {
    final uid = currentUserId;
    if (uid == null) return CloudContent.signedOut;

    try {
      return await (await _openEngine(uid)).hasData()
          ? CloudContent.hasData
          : CloudContent.empty;
    } on CloudOfflineException {
      return CloudContent.offline;
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Sync: can not read the cloud');
      return CloudContent.unknown;
    }
  });

  /// Deletes everything that the account of the session has in the cloud, and
  /// turns the synchronization off so it does not go up again. If it can not be
  /// finished, the synchronization goes on as before: try it again. The data of this
  /// device is not touched. [SyncResult.uploaded] is how much was deleted.
  Future<SyncResult> deleteCloudData() => _run((engine) async {
    // Also if this device is not the owner: the user does not want the data
    // in the cloud
    await _forgetSyncOffByRestore();
    final wasOwner = await ownerUid == engine.uid;

    await engine.cloud.ping();
    // If it is cut in the middle, the next synchronization has to notice that
    // the cloud lacks something
    if (wasOwner) await _store.compareEverythingNextTime();

    final deleted = await engine.deleteCloudData();

    if (wasOwner) {
      await setSyncEnabled(false);
      await _db.transaction(_store.reset);
      await _forgetSerial();
    }

    return SyncResult(SyncStatus.done, uploaded: deleted);
  }, checks: () async => null);

  Future<SyncResult> _sync(
    Future<int> Function(SyncEngine engine) download, {
    bool acceptsRestoredBackup = false,
    bool acceptsAnyOwner = false,
  }) => _run(
    (engine) async {
      final int downloaded;
      try {
        downloaded = await download(engine);
      } finally {
        await _saveSerial();
      }
      _lastDownload = DateTime.now();

      return _upload(engine, downloaded: downloaded);
    },
    checks: () => _findObstacle(
      acceptsRestoredBackup: acceptsRestoredBackup,
      acceptsAnyOwner: acceptsAnyOwner,
    ),
  );

  Future<SyncResult> _upload(SyncEngine engine, {int downloaded = 0}) async {
    final (:uploaded, :rejected) = await engine.upload();

    await _store.save(
      AppDataKey.syncLastSuccess,
      '${DateTime.now().millisecondsSinceEpoch}',
    );

    return SyncResult(
      SyncStatus.done,
      downloaded: downloaded,
      uploaded: uploaded,
      rejected: rejected,
      skipped: await _store.countSkipped(),
    );
  }

  Future<SyncStatus?> _findObstacle({
    bool acceptsRestoredBackup = false,
    bool acceptsAnyOwner = false,
  }) async {
    final isEnabled =
        await (_db.select(_db.userSettings)..where(
              (s) => s.settingKey.equalsValue(SettingKey.firebaseSyncEnabled),
            ))
            .map((s) => s.settingValue != '0')
            .getSingleOrNull();

    if (isEnabled == false) return SyncStatus.disabled;
    if (!acceptsAnyOwner && await ownerUid != currentUserId) {
      return SyncStatus.notOwner;
    }
    if (!acceptsRestoredBackup && await _isRestoredBackup()) {
      return SyncStatus.restoredBackup;
    }

    return null;
  }

  Future<SyncResult> _run(
    Future<SyncResult> Function(SyncEngine engine) action, {
    required Future<SyncStatus?> Function() checks,
  }) => _enqueue(() async {
    var result = const SyncResult(SyncStatus.signedOut);

    try {
      _status.add((isRunning: true, lastResult: _status.value.lastResult));

      await _claimAfterUpdate();

      final uid = currentUserId;
      if (uid == null) return result;

      // Before the checks: if a backup is restored after them, the engine will
      // find another one
      final serial = await _store.read(AppDataKey.syncSerial);
      final obstacle = await checks();
      result = obstacle != null
          ? SyncResult(obstacle)
          : await action(await _openEngine(uid, serial: serial));
    } on CloudOfflineException catch (e) {
      result = SyncResult(SyncStatus.offline, error: e);
    } on OwnerChangedException {
      result = const SyncResult(SyncStatus.notOwner);
    } on DatabaseReplacedException {
      result = const SyncResult(SyncStatus.restoredBackup);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Sync failed');
      result = SyncResult(SyncStatus.failed, error: e);
    } finally {
      Logger.printDebug('Sync: $result');
      _status.add((isRunning: false, lastResult: result));
    }

    return result;
  });

  Future<void> _queue = Future.value();
  int _queued = 0;

  /// Waits for the previous operations, so there is only one at the same time.
  Future<T> _enqueue<T>(Future<T> Function() action) {
    // When nothing is pending, the last one is not waited for: its future
    // belongs to the zone where it ran, that in the widget tests may be gone
    final previous = _queued++ == 0 ? Future<void>.value() : _queue;
    final result = previous.then((_) => action()).whenComplete(() {
      _queued--;
      // The synchronization writes there without telling it
      _db.markTablesUpdated([_db.appData]);
    });
    _queue = result.then((_) {}, onError: (_) {});

    return result;
  }

  Future<SyncEngine> _openEngine(String uid, {String? serial}) async =>
      SyncEngine(
        _db,
        _openCloud(uid),
        uid: uid,
        deviceId: await _deviceId,
        lastSerial: await _lastSerial ?? 0,
        serial: serial,
        onLegacyCredentials: (credentials, {required hadHiddenMode}) =>
            _onLegacyCredentials(
              credentials,
              uid,
              hadHiddenMode: hadHiddenMode,
            ),
        onSettingsChanged: _onSettingsChanged,
      );

  static Future<void> _saveLegacyCredentials(
    Json credentials,
    String uid, {
    required bool hadHiddenMode,
  }) async {
    final hasNewPin = await restoreLegacyCredentials(credentials, uid);
    if (!hasNewPin || !hadHiddenMode) return;

    await UserSettingService.instance.setItem(
      SettingKey.hiddenModeEnabled,
      '1',
    );
    await HiddenModeService.instance.init();
  }

  static void _applySettings(Map<SettingKey, String?> settings) {
    appStateSettings.addAll(settings);
    onGlobalAppStateRefresh?.call();
  }

  // ------------------------------- This device -------------------------------
  //
  // Out of the database, so they do not travel in the backups.

  Future<SharedPreferences> get _preferences => SharedPreferences.getInstance();

  Future<String> get _deviceId async {
    final key = '${_preferencesPrefix}sync_device';
    final preferences = await _preferences;
    final saved = preferences.getString(key);
    if (saved != null) return saved;

    final id = generateUUID();
    await preferences.setString(key, id);
    return id;
  }

  String get _serialKey => '${_preferencesPrefix}sync_serial';

  Future<int?> get _lastSerial async => (await _preferences).getInt(_serialKey);

  /// It never goes back: if the database is older, it is because a backup was
  /// restored, and we have to keep noticing it until the user decides.
  Future<void> _saveSerial() async {
    final serial = await _store.readSerial();

    if (serial != null &&
        serial.device == await _deviceId &&
        serial.number > (await _lastSerial ?? 0)) {
      await (await _preferences).setInt(_serialKey, serial.number);
    }
  }

  Future<void> _forgetSerial() async => (await _preferences).remove(_serialKey);

  /// Whether the database with this [AppDataKey.syncSerial] is not the one of
  /// the last synchronization, but an older one or one of another device.
  Future<bool> isFromBackup(String? syncSerial) async {
    final serial = SyncStore.parseSerial(syncSerial);
    final last = await _lastSerial;

    if (serial == null) return last != null;
    return serial.device != await _deviceId || serial.number < (last ?? 0);
  }

  Future<bool> _isRestoredBackup() async =>
      isFromBackup(await _store.read(AppDataKey.syncSerial));

  // -------------------------------- Automatic --------------------------------

  /// The newest change that we have tried to upload. If the cloud does not
  /// accept it, trying again after two seconds would not help.
  int? _lastTried;

  static const _uploadDelay = Duration(seconds: 2);
  static const _retryDelay = Duration(minutes: 5);
  static const _downloadInterval = Duration(minutes: 5);

  // It lasts as long as the app
  // ignore: cancel_subscriptions
  StreamSubscription<void>? _changes;
  Timer? _nextUpload;

  /// The last one that ended well.
  DateTime? _lastDownload;

  /// Whether the last synchronization has to be tried again, even if there is
  /// nothing to upload.
  bool _hasToRetry = false;

  bool get _hasDownloadedLately => switch (_lastDownload) {
    final date? => DateTime.now().difference(date) < _downloadInterval,
    null => false,
  };

  /// Synchronizes now, when something changes, and when the app is opened
  /// again. Call it when the app starts, after `Firebase.initializeApp()`.
  void start() {
    if (_changes != null) {
      unawaited(_syncOrRetry());
      return;
    }

    WidgetsBinding.instance.addObserver(this);
    _changes = _db
        .tableUpdates(TableUpdateQuery.onTable(_db.syncPending))
        .listen((_) => _scheduleUpload(_uploadDelay));

    unawaited(_syncOrRetry());
  }

  @visibleForTesting
  Future<void> stop() async {
    WidgetsBinding.instance.removeObserver(this);
    _nextUpload?.cancel();
    await _changes?.cancel();
    _changes = null;
    await _queue;
    _nextUpload?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed when !_hasDownloadedLately:
        unawaited(_syncOrRetry());
      // The auto-import process could have added something meanwhile
      case AppLifecycleState.resumed || AppLifecycleState.paused:
        _lastTried = null;
        unawaited(_uploadPending());
      default:
        break;
    }
  }

  Future<SyncResult> _syncOrRetry() async {
    final result = await syncNow();
    _retryIfFailed(result);

    return result;
  }

  void _retryIfFailed(SyncResult result) {
    _hasToRetry =
        result.status == SyncStatus.offline ||
        result.status == SyncStatus.failed;

    if (_hasToRetry) _scheduleUpload(_retryDelay);
  }

  void _scheduleUpload(Duration delay) {
    if (_nextUpload?.isActive ?? false) return;
    _nextUpload = Timer(delay, () => unawaited(_uploadPending()));
  }

  Future<void> _uploadPending() async {
    _nextUpload?.cancel();

    final newest = await _store.newestPending();
    if (currentUserId == null) return;
    if (!_hasToRetry && (newest == null || newest == _lastTried)) return;
    _lastTried = newest;

    // What this device has could be old: another one may have deleted the
    // account of what we are going to upload
    if (_hasToRetry ||
        !_hasDownloadedLately ||
        (await _store.readCursors() ?? const {}).isEmpty) {
      await _syncOrRetry();
      return;
    }

    final result = await _run((engine) async {
      // Without connection, Firestore would keep the changes to send them
      // later, when they may not be the last ones
      await engine.cloud.ping();

      await _db.transaction(engine.countSync);
      await _saveSerial();

      return _upload(engine);
    }, checks: _findObstacle);
    _retryIfFailed(result);
  }
}
