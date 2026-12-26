import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Expression, OrderBy;
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:rxdart/rxdart.dart';

/// Max consecutive wrong PIN attempts before having to wait.
const int kMaxAttempts = 5;

/// How long the PIN is not accepted after [kMaxAttempts] wrong attempts.
const Duration kCooldown = Duration(seconds: 30);

/// Service that manages the app "Hidden Mode": a stronger-than-private-mode
/// layer that removes savings accounts (and their transactions / balances) from
/// every visible dashboard while the app is locked.
///
/// Storage layout:
///  - [SettingKey.hiddenModeEnabled]  — DB (user preference, survives backup).
///  - PIN hash + salt                 — [FlutterSecureStorage] only. Never DB.
///    Rationale: the app exports/imports the Drift DB as a backup; the PIN
///    must NOT travel in that file.
///
/// Any screen, export or assistant tool that shows accounts or transactions MUST
/// get them through this service, otherwise it will silently leak savings data
/// when locked:
///  - Accounts: [visibleAccounts], [visibleAccountIdsStream] or [isHidden].
///  - Transactions: [applyTo].
class HiddenModeService with WidgetsBindingObserver {
  HiddenModeService._();
  static final HiddenModeService instance = HiddenModeService._();

  /// Test-only constructor. Allows injecting an alternative secure storage, a
  /// custom [AccountService], and an in-memory feature-flag store so unit tests
  /// don't have to spin up the real Drift DB (which requires path_provider).
  @visibleForTesting
  HiddenModeService.forTesting({
    required FlutterSecureStorage storage,
    UserSettingService? userSettingService,
    AccountService? accountService,
    bool? initialEnabled,
  }) : _storage = storage,
       _userSettingService = userSettingService ?? UserSettingService.instance,
       _accountService = accountService ?? AccountService.instance,
       _testEnabledOverride = initialEnabled;

  // ─────────── Storage wiring ───────────

  FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  UserSettingService _userSettingService = UserSettingService.instance;
  AccountService _accountService = AccountService.instance;

  /// When non-null, overrides the DB-backed feature flag with an in-memory
  /// value. Only set via [HiddenModeService.forTesting] so we don't need to
  /// stand up a real Drift instance in unit tests.
  bool? _testEnabledOverride;

  static const _kPinHashKey = 'hidden_mode_pin_hash';
  static const _kPinSaltKey = 'hidden_mode_pin_salt';
  static const _kFailedAttemptsKey = 'hidden_mode_failed_attempts';
  static const _kRetryAtKey = 'hidden_mode_retry_at';

  /// Whether the feature is on, as of the last [init] or change of the flag.
  bool _enabled = false;

  // ─────────── Reactive state ───────────

  /// Seeded locked so callers never observe a "leaked" false before [init].
  final BehaviorSubject<bool> _isLockedController =
      BehaviorSubject<bool>.seeded(true);

  /// Emits true when the user is locked out (filter savings) and false when
  /// unlocked (show everything). While the feature is disabled the service
  /// keeps this stream on `false` so dependent streams behave transparently.
  Stream<bool> get isLockedStream => _isLockedController.stream.distinct();

  /// Synchronous view of the current locked state (defaults to `true`).
  bool get isLocked => _isLockedController.value;

  /// Built lazily on first access so tests that replace [_accountService] via
  /// [forTesting] get the injected instance.
  ValueConnectableStream<List<String>>? _visibleAccountIdsStream;
  StreamSubscription<List<String>>? _visibleAccountIdsConnection;

  /// IDs of the accounts that should be visible at any given moment.
  ///
  /// - Locked  → every [AccountType.normal] account id.
  /// - Unlocked → every account id (including savings).
  ///
  /// Emits distinct values only so downstream queries are not re-fired on
  /// spurious ticks.
  ///
  /// Every subscriber shares the same query. It stays connected for the whole
  /// life of the service: `shareValue()` closes the stream forever once the last
  /// listener leaves (e.g. after signing out), and the next ones would not know
  /// that the app was locked.
  Stream<List<String>> get visibleAccountIdsStream {
    final current = _visibleAccountIdsStream;
    if (current != null) return current;

    final stream = visibleAccounts()
        .map((accounts) => accounts.map((a) => a.id).toList(growable: false))
        .distinct(_listEquals)
        .publishValue();
    _visibleAccountIdsConnection = stream.connect();

    return _visibleAccountIdsStream = stream;
  }

  /// Whether [account] can not be shown now.
  bool isHidden(Account account) =>
      isLocked && account.type == AccountType.saving;

  /// Like [AccountService.getAccounts], without the accounts that are hidden
  /// while the app is locked. Emits again when it is locked or unlocked.
  Stream<List<Account>> visibleAccounts({
    Expression<bool> Function(Accounts acc, Currencies curr)? predicate,
    OrderBy Function(Accounts acc, Currencies curr)? orderBy,
  }) => Rx.combineLatest2(
    isLockedStream,
    _accountService.getAccounts(predicate: predicate, orderBy: orderBy),
    (_, accounts) => accounts.whereNot(isHidden).toList(),
  );

  /// The [filters], also leaving out every transaction that touches a hidden
  /// account while the app is locked. That includes the transfers with only one
  /// side hidden. Emits again when it is locked or unlocked.
  Stream<TransactionFilterSet> applyTo(TransactionFilterSet filters) =>
      Rx.combineLatest2(
            isLockedStream,
            _accountService.getAccounts(
              predicate: (acc, curr) =>
                  acc.type.equalsValue(AccountType.saving),
            ),
            (_, accounts) => accounts
                .where(isHidden)
                .map((a) => a.id)
                .toList(growable: false),
          )
          .distinct(_listEquals)
          .map(
            (hiddenIds) => hiddenIds.isEmpty
                ? filters
                : filters.copyWith(
                    excludeAccountsIDs: {
                      ...?filters.excludeAccountsIDs,
                      ...hiddenIds,
                    },
                  ),
          );

  static bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // ─────────── Feature flag ───────────

  /// Whether the Hidden Mode feature is currently enabled.
  ///
  /// Reads from the in-memory [appStateSettings] cache first (populated at
  /// boot by [UserSettingService.initializeGlobalStateMap]) and falls back to
  /// the DB stream for the rare case the cache is empty. Tests can pre-seed a
  /// value via [HiddenModeService.forTesting] to bypass the DB entirely.
  Future<bool> isEnabled() async {
    if (_testEnabledOverride != null) return _testEnabledOverride!;
    final cached = appStateSettings[SettingKey.hiddenModeEnabled];
    if (cached != null) return cached == '1';
    final stored = await _userSettingService
        .getSettingFromDB(SettingKey.hiddenModeEnabled)
        .first;
    return stored == '1';
  }

  Future<void> _setEnabled(bool v) async {
    if (_testEnabledOverride != null) {
      _testEnabledOverride = v;
    } else {
      await _userSettingService.setItem(
        SettingKey.hiddenModeEnabled,
        v ? '1' : '0',
      );
    }
    _enabled = v;
  }

  // ─────────── PIN management ───────────

  /// Whether a PIN has been provisioned in secure storage.
  Future<bool> hasPin() async {
    final hash = await _storage.read(key: _kPinHashKey);
    final salt = await _storage.read(key: _kPinSaltKey);
    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  // for Firebase sync only
  Future<String?> readPinHash() => _storage.read(key: _kPinHashKey);

  // for Firebase sync only
  Future<String?> readPinSalt() => _storage.read(key: _kPinSaltKey);

  // for Firebase sync only — saves the PIN of the cloud, if this device does
  // not have one: the one of the cloud may be older, or even forgotten.
  Future<void> writePinHashAndSalt(String hash, String salt) async {
    if (await hasPin()) return;
    await _storage.write(key: _kPinSaltKey, value: salt);
    await _storage.write(key: _kPinHashKey, value: hash);
  }

  /// Generate a fresh 16-byte salt, hash with SHA-256 and persist both.
  /// After a successful setPin the feature is toggled on and the service is
  /// left in the locked state.
  Future<void> setPin(String pin) async {
    final salt = _generateSalt();
    final hash = _hashPin(salt: salt, pin: pin);
    await _storage.write(key: _kPinSaltKey, value: salt);
    await _storage.write(key: _kPinHashKey, value: hash);
    await clearFailedAttempts();
    await _setEnabled(true);
    _isLockedController.add(true);
  }

  /// Compare [pin] against stored hash and, on success, flip the service into
  /// the unlocked state. Returns whether the pin matched.
  Future<bool> unlock(String pin) async {
    final ok = await validatePin(pin);
    if (ok) {
      _isLockedController.add(false);
    }
    return ok;
  }

  /// Validate a pin without mutating the locked state. Used by flows that
  /// need to re-prompt for the current pin (change pin, disable).
  ///
  /// The wrong ones count for [cooldownLeft]. Until it ends, no pin is valid.
  Future<bool> validatePin(String pin) async {
    if (await cooldownLeft() > Duration.zero) return false;

    final salt = await _storage.read(key: _kPinSaltKey);
    final storedHash = await _storage.read(key: _kPinHashKey);
    if (salt == null || storedHash == null) {
      return false;
    }
    final candidate = _hashPin(salt: salt, pin: pin);
    final ok = _constantTimeEquals(candidate, storedHash);
    if (ok) {
      await clearFailedAttempts();
    } else {
      await _registerFailedAttempt();
    }
    return ok;
  }

  // ─────────── Failed attempts ───────────

  int _failedAttempts = 0;
  DateTime? _retryAt;
  bool _attemptsLoaded = false;

  /// Consecutive wrong PINs. They are also saved in the device, so closing the
  /// dialog or the app does not give more attempts.
  int get failedAttempts => _failedAttempts;

  /// Time left until the PIN can be tried again. Zero if it is possible now.
  Future<Duration> cooldownLeft() async {
    if (!_attemptsLoaded) {
      final attempts = await _storage.read(key: _kFailedAttemptsKey);
      final retryAt = await _storage.read(key: _kRetryAtKey);
      _failedAttempts = int.tryParse(attempts ?? '') ?? 0;
      _retryAt = DateTime.tryParse(retryAt ?? '');
      _attemptsLoaded = true;
    }

    final retryAt = _retryAt;
    if (retryAt == null) return Duration.zero;

    final left = retryAt.difference(DateTime.now());
    if (left <= Duration.zero) {
      await clearFailedAttempts();
      return Duration.zero;
    }
    // The clock of the device may have been moved back
    return left > kCooldown ? kCooldown : left;
  }

  Future<void> _registerFailedAttempt() async {
    _failedAttempts++;
    await _storage.write(key: _kFailedAttemptsKey, value: '$_failedAttempts');
    if (_failedAttempts >= kMaxAttempts) {
      _retryAt = DateTime.now().add(kCooldown);
      await _storage.write(
        key: _kRetryAtKey,
        value: _retryAt!.toIso8601String(),
      );
    }
  }

  /// Allows new attempts, after a valid PIN or when the wait has ended.
  Future<void> clearFailedAttempts() async {
    _failedAttempts = 0;
    _retryAt = null;
    _attemptsLoaded = true;
    await _storage.delete(key: _kFailedAttemptsKey);
    await _storage.delete(key: _kRetryAtKey);
  }

  /// Force re-lock. Idempotent, and a no-op while the feature is disabled.
  void lock() {
    if (_enabled) _isLockedController.add(true);
  }

  /// Flip the service into the unlocked state without validating a PIN.
  ///
  /// Used exclusively by the PIN modal's biometric shortcut (Android/iOS
  /// fingerprint or face unlock). The actual `local_auth` call happens at the
  /// UI layer — this method only mutates the reactive lock state once the OS
  /// has reported a successful authentication. It is *not* a fallback for an
  /// unknown PIN: without OS-level biometrics available the UI does not expose
  /// this path.
  void unlockWithBiometric() {
    _isLockedController.add(false);
  }

  /// Replace the current PIN with [newPin] after validating [oldPin].
  /// Generates a new salt so the hash changes even if the pin is reused.
  Future<void> changePin(String oldPin, String newPin) async {
    final ok = await validatePin(oldPin);
    if (!ok) {
      throw StateError('Current PIN does not match.');
    }
    final salt = _generateSalt();
    final hash = _hashPin(salt: salt, pin: newPin);
    await _storage.write(key: _kPinSaltKey, value: salt);
    await _storage.write(key: _kPinHashKey, value: hash);
  }

  /// Tear down Hidden Mode. Requires the current [pin] to avoid accidental
  /// disable from a UI bug. Clears secure storage, flips the feature off and
  /// leaves the service unlocked so the app behaves as if the feature never
  /// existed.
  Future<void> disableHiddenMode(String pin) async {
    final ok = await validatePin(pin);
    if (!ok) {
      throw StateError('PIN does not match. Cannot disable Hidden Mode.');
    }
    await _storage.delete(key: _kPinHashKey);
    await _storage.delete(key: _kPinSaltKey);
    await _setEnabled(false);
    _isLockedController.add(false);
  }

  /// Like [disableHiddenMode], for a user that forgot the PIN. As in
  /// [unlockWithBiometric], the caller must have authenticated the user with
  /// the credentials of the device.
  Future<void> disableWithDeviceAuth() async {
    await _setEnabled(false);
    _isLockedController.add(false);
    try {
      await _storage.delete(key: _kPinHashKey);
      await _storage.delete(key: _kPinSaltKey);
      await clearFailedAttempts();
    } catch (e, stack) {
      // The storage may be the reason why the PIN was not accepted
      Logger.recordError(e, stack, reason: 'Hidden Mode PIN not deleted');
    }
  }

  // ─────────── Lifecycle ───────────

  /// Initialise the service state at app boot.
  ///
  /// Contract:
  /// - If the feature is enabled and a PIN exists → start locked.
  /// - If the feature is enabled but no PIN exists → treat as corrupted
  ///   (classic backup/restore scenario where the DB preference survived but
  ///   the secure-storage key did not). Force the feature off and log.
  /// - If the feature is enabled but the secure storage can not be read → stay
  ///   locked. The PIN is probably there.
  /// - If the feature is disabled → stay unlocked.
  Future<void> init() async {
    _enabled = await isEnabled();
    if (!_enabled) {
      _isLockedController.add(false);
      return;
    }

    final bool pinPresent;
    try {
      pinPresent = await hasPin();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Hidden Mode PIN not readable');
      _isLockedController.add(true);
      return;
    }

    if (!pinPresent) {
      Logger.printDebug(
        '[HiddenModeService] Feature was enabled but no PIN present '
        '(likely restored from backup). Resetting flag to off.',
      );
      await _setEnabled(false);
      _isLockedController.add(false);
      return;
    }

    _isLockedController.add(true);
  }

  /// Runs [init] again if the flag was changed from outside of this service,
  /// e.g. after restoring a backup.
  ///
  /// Unlike [init], it never turns the feature off because of a missing PIN: in
  /// a new device, the sync downloads the flag before the PIN.
  Future<void> reloadIfChanged() async {
    final enabled = await isEnabled();
    if (enabled == _enabled) return;
    // If it can not be read, init() locks the app
    if (enabled && !await hasPin().catchError((_) => true)) return;
    await init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-lock whenever the app loses foreground. `paused` covers Home button,
    // `inactive` covers transitional states on iOS/Android (app switcher,
    // incoming call) — both should hide the data.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      lock();
    }
  }

  /// Close internal streams. Mainly for tests.
  @visibleForTesting
  Future<void> dispose() async {
    await _visibleAccountIdsConnection?.cancel();
    await _isLockedController.close();
  }

  // ─────────── Crypto helpers ───────────

  String _generateSalt() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPin({required String salt, required String pin}) {
    final bytes = utf8.encode('$salt$pin');
    return sha256.convert(bytes).toString();
  }

  /// Constant-time string compare. Prevents timing side-channels even though
  /// secure_storage already isolates the hash.
  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
