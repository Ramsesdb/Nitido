import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/utils/app_reset.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_client.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// A proposal that could not be added to the inbox.
typedef MailboxRejected = ({String id, AiRejectedRow row});

/// What a collect brought: the ids of the new proposals of the inbox, and why it
/// failed, if it did.
typedef MailboxCollection = ({List<String> added, MailboxProblem? problem});

/// How the mailbox is, for the screens.
class MailboxState {
  const MailboxState({
    this.config,
    this.status,
    this.problem,
    this.rejected = const [],
    this.collectedAt,
  });

  /// Null until the user sets it up.
  final MailboxConfig? config;

  /// The last answer of the server.
  final MailboxStatus? status;

  /// Why the last try did not work.
  final MailboxProblem? problem;

  /// Proposals that could not be added. They stay in the server until the user
  /// discards them.
  final List<MailboxRejected> rejected;

  /// The last time that everything was collected.
  final DateTime? collectedAt;

  bool get isConnected => config?.address != null;

  /// Proposals that expired in the server, and the user does not know about.
  int get newExpired {
    final expired = (status?.expired ?? 0) - (config?.expiredSeen ?? 0);
    return expired > 0 ? expired : 0;
  }

  /// The problem stays until another collect says otherwise.
  MailboxState _with({
    MailboxConfig? config,
    MailboxStatus? status,
    List<MailboxRejected>? rejected,
  }) => MailboxState(
    config: config ?? this.config,
    status: status ?? this.status,
    problem: problem,
    rejected: rejected ?? this.rejected,
    collectedAt: collectedAt,
  );
}

/// The mailbox of Claude: a server of the user where their AI leaves what it
/// proposes, that the app collects into the inbox. Nothing is a transaction
/// until the user confirms it there. It is off until the user sets it up.
///
/// Everything goes one at a time, and nothing is told to the server to be saved
/// before it is.
class AiMailbox with WidgetsBindingObserver {
  AiMailbox._();

  static final instance = AiMailbox._();

  /// Where the requests go through. The tests set a fake server.
  @visibleForTesting
  http.Client? httpClient;

  /// The synchronization of the data, the one of the app unless the tests set
  /// another.
  @visibleForTesting
  FirebaseSyncService? sync;

  final _state = ValueNotifier(const MailboxState());
  ValueListenable<MailboxState> get state => _state;

  /// Told how many movements are waiting, when a collect that nobody asked for
  /// brings new ones.
  Future<void> Function(int count)? onNewProposals;

  /// What is running, for the next one to wait.
  Future<void>? _queue;
  bool _isPaused = false;
  StreamSubscription<bool>? _lockChanges;

  /// The catalog that the server has, to not send it again if nothing changed.
  String? _sentCatalog;

  String? _userAgent;

  /// Called once, when the app has painted its first screen.
  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    onNewProposals =
        LocalNotificationService.instance.showNewPendingNotification;
    // Turning the Hidden Mode on takes the saving accounts out of the server
    _lockChanges = HiddenModeService.instance.isLockedStream.skip(1).listen((
      isLocked,
    ) {
      if (isLocked) unawaited(_updateCatalog());
    });
    // The screens know how it is set up without waiting for the network
    await load();
    await collect();
  }

  @visibleForTesting
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _lockChanges?.cancel();
    _lockChanges = null;
    onNewProposals = null;
    _queue = null;
    _isPaused = false;
    _sentCatalog = null;
    _state.value = const MailboxState();
    httpClient = null;
    sync = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(collect());
  }

  /// Reads how it is set up.
  Future<void> load() => _serialize(() async {
    final config = await _load();
    _state.value = config == null
        ? const MailboxState()
        : _state.value._with(config: config);
  });

  /// Starts to set it up, with new keys. The ones that there are stay.
  Future<void> setUp() => _serialize(() async {
    await _save(await _load() ?? MailboxConfig.create());
  });

  /// Tests the connection with both keys, and keeps the address. Throws
  /// [MailboxException].
  Future<void> connect(String address) => _serialize(() async {
    final origin = mailboxAddress(address);
    if (origin == null) {
      throw const MailboxException(MailboxProblem.badAddress);
    }

    final config = await _require();
    final client = await _client(config, address: origin);
    final status = await client.status();
    if (!status.hasAiKey) {
      throw const MailboxException(MailboxProblem.wrongAiKey);
    }
    await client.checkAiKey(config.aiKey);

    _sentCatalog = null;
    // What expired before this is not of this app
    await _save(config.copyWith(address: origin, expiredSeen: status.expired));
    _state.value = _state.value._with(status: status);
  });

  /// Keeps what the user chose to share, and sends it. [shown] are the accounts
  /// that could be chosen: the others stay as they were. Throws
  /// [MailboxException], with the choice already kept.
  Future<void> share({
    required Set<String> accounts,
    required Set<String> shown,
    required Set<String> categories,
  }) => _serialize(() async {
    final config = await _require();
    final changed = config.copyWith(
      sharedAccounts: {
        ...accounts,
        ...?config.sharedAccounts?.difference(shown),
      },
      sharedCategories: categories,
    );
    await _save(changed);
    if (changed.address != null) {
      await _sendCatalog(await _client(changed), changed);
    }
  });

  /// Brings what is waiting into the inbox, and tells the server that it is
  /// saved. It never throws. [isAsked] when the user is waiting for it. Null if
  /// it is not connected, or it can not collect now.
  Future<MailboxCollection?> collect({bool isAsked = false}) =>
      _serialize(() async {
        var config = await _load();
        if (config?.address == null || await _isHeld()) return null;

        final added = <String>[];
        List<MailboxRejected>? rejected;
        MailboxStatus? status;
        MailboxProblem? problem;
        try {
          final client = await _client(config!);
          status = await client.status();
          if (status.expired < config.expiredSeen) {
            config = config.copyWith(expiredSeen: status.expired);
            await _save(config);
          }

          rejected = [];
          if (status.pending > 0) await _receive(client, added, rejected);
          // The server only keeps the catalog for some days
          if (config.sharedAccounts != null) {
            await _sendCatalog(client, config);
          }
        } on MailboxException catch (e) {
          problem = e.problem;
        } catch (e, stack) {
          Logger.recordError(e, stack, reason: 'Mailbox: collect failed');
          problem = MailboxProblem.failed;
        }

        final previous = _state.value;
        _state.value = MailboxState(
          config: config,
          status: status ?? previous.status,
          problem: problem,
          rejected: rejected ?? previous.rejected,
          collectedAt: problem == null ? DateTime.now() : previous.collectedAt,
        );

        if (!isAsked && added.isNotEmpty) await _tellNew();
        return (added: added, problem: problem);
      });

  Future<void> _receive(
    MailboxClient client,
    List<String> added,
    List<MailboxRejected> rejected,
  ) async {
    // What is before the last ':' of the reference tells the calls of the AI
    // apart: equal rows of different calls are possible duplicates
    String refOf(String id) => 'ai:$id';

    final proposals = await client.proposals();
    final result = await AiPasteImport.instance.addRows([
      for (final (:id, :movement) in proposals) (ref: refOf(id), row: movement),
    ], sender: kAiMailboxSender);
    added.addAll(result.added);
    rejected.addAll([
      for (final row in result.rejected)
        (id: row.ref.substring('ai:'.length), row: row),
    ]);

    // Only what is saved. Paused meanwhile, or before the user chooses between
    // this data and the cloud, it may be replaced: they stay in the server
    final saved = [
      for (final (:id, movement: _) in proposals)
        if (await DedupeChecker.instance.hasAiRow(refOf(id))) id,
    ];
    if (saved.isEmpty || _isPaused) return;

    final sync = this.sync ?? FirebaseSyncService.instance;
    if (await sync.isWaitingForChoice()) return;
    await client.collect(saved);
  }

  /// Takes out of the server the proposals that could not be added. Throws
  /// [MailboxException].
  Future<void> discard(List<MailboxRejected> rows) => _serialize(() async {
    final ids = {for (final row in rows) row.id};
    await (await _client(await _require())).collect([...ids]);
    _state.value = _state.value._with(
      rejected: [
        for (final row in _state.value.rejected)
          if (!ids.contains(row.id)) row,
      ],
    );
  });

  /// The user knows about the proposals that expired.
  Future<void> dismissExpired() => _serialize(() async {
    final expired = _state.value.status?.expired;
    final config = await _load();
    if (expired == null || config == null) return;
    await _save(config.copyWith(expiredSeen: expired));
  });

  /// Empties the server and forgets its keys. Throws [MailboxException] if the
  /// server can not be emptied, unless [isForced].
  Future<void> disconnect({bool isForced = false}) => _serialize(() async {
    final config = await _load();
    if (config?.address != null) {
      try {
        await (await _client(config!)).wipe();
      } on MailboxException {
        if (!isForced) rethrow;
      }
    }
    await MailboxStore.instance.clear();
    _sentCatalog = null;
    _state.value = const MailboxState();
  });

  /// Waits for what is running, and collects nothing until [resume]: what it
  /// would save is going to be deleted.
  Future<void> pause() async {
    _isPaused = true;
    await _queue;
  }

  void resume() {
    _isPaused = false;
    unawaited(load());
  }

  /// Runs [action], that replaces the data of the app, paused: what was saved
  /// meanwhile would go with it, and the server would not have it anymore.
  Future<T> withoutCollecting<T>(Future<T> Function() action) async {
    await pause();
    try {
      return await action();
    } finally {
      resume();
    }
  }

  /// Empties the server before its keys are deleted with the data of the app.
  /// Best effort: what is left there expires.
  Future<void> wipeForReset() async {
    try {
      final config = await MailboxStore.instance.load();
      if (config?.address == null) return;

      final client = await _client(config!);
      await client.wipe().timeout(const Duration(seconds: 10));
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Reset: mailbox not emptied');
    }
  }

  /// Nothing goes between the server and the data while it is being replaced,
  /// or while [resetApp] did not finish: these keys are of what was deleted.
  Future<bool> _isHeld() async => _isPaused || await isResetUnfinished();

  Future<void> _updateCatalog() => _serialize(() async {
    final config = await _load();
    if (config?.address == null ||
        config?.sharedAccounts == null ||
        await _isHeld()) {
      return;
    }

    try {
      await _sendCatalog(await _client(config!), config, isOnlyIfChanged: true);
    } catch (e, stack) {
      // The next collect sends it again
      Logger.recordError(e, stack, reason: 'Mailbox: catalog not sent');
    }
  });

  Future<void> _sendCatalog(
    MailboxClient client,
    MailboxConfig config, {
    bool isOnlyIfChanged = false,
  }) async {
    final catalog = await sharedMailboxCatalog(config);
    final written = jsonEncode(catalog);
    if (isOnlyIfChanged && written == _sentCatalog) return;

    await client.saveCatalog(catalog);
    _sentCatalog = written;
  }

  Future<void> _tellNew() async {
    try {
      await onNewProposals?.call(
        await PendingImportService.instance.countPending(),
      );
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Mailbox: notification not shown');
    }
  }

  Future<MailboxConfig?> _load() async {
    try {
      return await MailboxStore.instance.load();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Mailbox: keys not readable');
      return null;
    }
  }

  /// The setup that an action needs.
  Future<MailboxConfig> _require() async {
    final config = await _load();
    if (config == null) throw const MailboxException(MailboxProblem.failed);
    return config;
  }

  Future<void> _save(MailboxConfig config) async {
    await MailboxStore.instance.save(config);
    _state.value = _state.value._with(config: config);
  }

  Future<MailboxClient> _client(
    MailboxConfig config, {
    String? address,
  }) async => MailboxClient(
    address: address ?? config.address!,
    appKey: config.appKey,
    userAgent: _userAgent ??= await _readUserAgent(),
    httpClient: httpClient ??= http.Client(),
  );

  static Future<String> _readUserAgent() async {
    try {
      return 'Nitido/${(await PackageInfo.fromPlatform()).version}';
    } catch (_) {
      return 'Nitido';
    }
  }

  Future<T> _serialize<T>(Future<T> Function() action) async {
    final previous = _queue;
    final done = Completer<void>();
    _queue = done.future;
    try {
      await previous;
      return await action();
    } finally {
      done.complete();
      if (identical(_queue, done.future)) _queue = null;
    }
  }
}
