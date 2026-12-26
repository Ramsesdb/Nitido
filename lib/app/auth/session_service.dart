import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/app/auth/session_account.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/utils/app_reset.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/logger.dart';

enum SignInResult {
  newUser,

  /// The user already has data, here or in the cloud.
  returningUser,

  /// Same as [returningUser], but this device has a restored backup, and the
  /// user has to choose between it and the cloud.
  restoredBackup,

  // With the rest there is no session.
  cancelled,

  /// We do not know if the user already has data in the cloud.
  offline,
  failed,

  /// The data of the other account could not be deleted, or not completely.
  notDeleted;

  bool get isSignedIn => switch (this) {
    newUser || returningUser || restoredBackup => true,
    _ => false,
  };
}

/// What to do with the data that was written without an account, when the
/// account already has other data in the cloud.
enum LocalDataChoice { merge, useCloud }

enum DeletionResult {
  done,

  /// There is nothing left in the app, but some file or key could not be
  /// deleted.
  incomplete,

  /// The cloud could still have something. This device was not touched.
  cloudFailed,

  /// This device still has everything.
  deviceFailed,
}

enum AccountDeletionResult {
  done,
  cancelled,

  /// The user could not prove that the account is theirs. Nothing was deleted.
  notVerified,
  cloudFailed,

  /// The cloud is already empty, but the account still exists.
  accountFailed,
}

/// Signs in and out, and decides what happens with the data of this device.
/// The data of two people is never mixed.
class SessionService {
  SessionService._() : _account = const GoogleAccount();

  @visibleForTesting
  SessionService.forTesting(this._account, {required FirebaseSyncService sync})
    : _sync = sync;

  static SessionService _instance = SessionService._();
  static SessionService get instance => _instance;

  @visibleForTesting
  static set instance(SessionService service) => _instance = service;

  final SessionAccount _account;
  FirebaseSyncService? _sync;

  // Late, so the tests that replace the instance do not create it
  FirebaseSyncService get sync => _sync ??= FirebaseSyncService.instance;

  AppDB get _db => AppDB.instance;

  /// The name of the account of the last [signIn].
  String? userName;

  bool get isSignedIn => sync.currentUserId != null;

  /// Whether the user has written something in this device.
  Future<bool> hasLocalData() async {
    const tables = ['accounts', 'transactions', 'debts', 'goals', 'budgets'];

    return _db
        .customSelect(
          'SELECT ${tables.map((it) => 'EXISTS (SELECT 1 FROM $it)').join(' OR ')} '
          'AS hasData',
        )
        .map((row) => row.read<bool>('hasData'))
        .getSingle();
  }

  /// Signs in and brings the data of the cloud. Nothing changes in this device
  /// until we know what the cloud has.
  ///
  /// [confirmReplacing] is for when the data of this device is of another
  /// account: it has to be deleted to go on.
  Future<SignInResult> signIn({
    required Future<bool> Function() confirmReplacing,
    required Future<LocalDataChoice?> Function() chooseData,
  }) async {
    var result = SignInResult.failed;

    try {
      // Whoever owned the data before updating the app is not this user
      if (!isSignedIn) await sync.syncNow();

      final user = await _account.signIn();
      result = user == null
          ? SignInResult.cancelled
          : await _enter(user, confirmReplacing, chooseData);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Sign-in failed');
      result = SignInResult.failed;
    }

    if (!result.isSignedIn) await leave();

    return result;
  }

  Future<SignInResult> _enter(
    SessionUser user,
    Future<bool> Function() confirmReplacing,
    Future<LocalDataChoice?> Function() chooseData,
  ) async {
    final owner = await sync.ownerUid;
    final isReturningHere = owner == user.uid && await hasLocalData();

    if (!isReturningHere) {
      final cloud = await sync.peekCloud();
      if (cloud == CloudContent.offline) return SignInResult.offline;
      if (cloud != CloudContent.empty && cloud != CloudContent.hasData) {
        return SignInResult.failed;
      }

      var hasToReset = false;

      if (owner != null && owner != user.uid) {
        if (!await confirmReplacing()) return SignInResult.cancelled;
        hasToReset = true;
      } else if (cloud == CloudContent.hasData && await hasLocalData()) {
        final choice = await chooseData();
        if (choice == null) return SignInResult.cancelled;
        hasToReset = choice == LocalDataChoice.useCloud;
      }

      if (hasToReset && !await _reset()) return SignInResult.notDeleted;
    }

    userName = user.name;
    await _saveUser(user);
    await sync.claimOwnership();
    await sync.setSyncEnabled(true);

    final SyncResult(:status) = await sync.syncNow();

    // Whoever already had everything here can wait for the next one
    if (status != SyncStatus.done && !isReturningHere) {
      return status == SyncStatus.offline
          ? SignInResult.offline
          : SignInResult.failed;
    }

    final hasData = await hasLocalData();

    // The name that a returning user has in the cloud is the good one
    if (!hasData && user.name != null) {
      await UserSettingService.instance.setItem(SettingKey.userName, user.name);
    }

    await AppDataService.instance.setItem(
      AppDataKey.onboarded,
      '1',
      updateGlobalState: true,
    );

    if (status == SyncStatus.restoredBackup) return SignInResult.restoredBackup;
    return hasData ? SignInResult.returningUser : SignInResult.newUser;
  }

  /// Not with INSERT OR REPLACE: it would delete the row, and with it the
  /// author of the transactions.
  Future<void> _saveUser(SessionUser user) {
    final now = DateTime.now();

    return _db
        .into(_db.users)
        .insert(
          UsersCompanion.insert(
            id: user.uid,
            email: user.email ?? '',
            displayName: Value(user.name),
            createdAt: now,
            lastLogin: Value(now),
          ),
          onConflict: DoUpdate(
            (_) => UsersCompanion(
              email: Value(user.email ?? ''),
              displayName: Value(user.name),
              lastLogin: Value(now),
            ),
          ),
        );
  }

  /// Prepares this device to be used without an account. If it already has
  /// data, it stays and there is no onboarding.
  Future<void> continueWithoutAccount() async {
    // One could be left from a sign-in that was cut in the middle
    if (isSignedIn) await sync.signOut();

    final appData = AppDataService.instance;

    if (await hasLocalData()) {
      await appData.setItem(AppDataKey.introSeen, '1');
    } else if (await sync.ownerUid != null) {
      // Without data, this device is not of anybody
      await sync.forgetLocalData(() async {});
    }

    await appData.setItem(AppDataKey.onboarded, '1', updateGlobalState: true);
  }

  /// Uploads what is left. Returns whether the cloud has everything, except the
  /// receipts, that only exist in this device.
  Future<bool> isEverythingInCloud() async {
    final result = await sync.syncNow();
    return result.status == SyncStatus.done && result.rejected == 0;
  }

  /// Closes the session and goes back to the beginning. The data stays here. It
  /// throws if the session can not be closed.
  Future<void> signOut() async {
    await _account.forget();
    await sync.signOut();
    await _forgetIntro();
  }

  /// Deletes everything of this device, and closes the session. With
  /// [alsoCloud], also what the account has in the cloud.
  Future<DeletionResult> deleteData({bool alsoCloud = false}) async {
    if (alsoCloud) {
      final result = await sync.deleteCloudData();
      if (result.status != SyncStatus.done) return DeletionResult.cloudFailed;
    }

    final bool isComplete;
    try {
      isComplete = await _reset();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not delete the data');
      return DeletionResult.deviceFailed;
    }

    // There is nothing left to upload, so it does not matter if this fails
    await leave();

    return isComplete ? DeletionResult.done : DeletionResult.incomplete;
  }

  /// Deletes the account and what it has in the cloud. The data stays in this
  /// device, that goes on without an account.
  Future<AccountDeletionResult> deleteAccount() async {
    try {
      if (!await _account.reauthenticate()) {
        return AccountDeletionResult.cancelled;
      }
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not verify the account');
      return AccountDeletionResult.notVerified;
    }

    final result = await sync.deleteCloudData();
    if (result.status != SyncStatus.done) {
      return AccountDeletionResult.cloudFailed;
    }

    try {
      await _account.delete();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not delete the account');
      return AccountDeletionResult.accountFailed;
    }

    return AccountDeletionResult.done;
  }

  /// Closes the session, if there is any, without stopping if it fails.
  @visibleForTesting
  Future<void> leave() async {
    await _account.forget();
    if (!isSignedIn) return;

    try {
      await sync.signOut();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not sign out');
    }
  }

  Future<bool> _reset() => resetApp(sync: sync);

  Future<void> _forgetIntro() async {
    await AppDataService.instance.setItem(AppDataKey.introSeen, null);
    await AppDataService.instance.setItem(
      AppDataKey.onboarded,
      null,
      updateGlobalState: true,
    );
  }
}
