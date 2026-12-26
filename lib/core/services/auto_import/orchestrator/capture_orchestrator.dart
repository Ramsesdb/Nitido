import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/core/services/auto_import/allowed_packages.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/capture/binance_api_capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/notification_capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/sms_capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:nitido/core/services/auto_import/capture/capture_health_monitor.dart';
import 'package:nitido/core/services/auto_import/capture/models/capture_event.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/dedupe/notif_fingerprint.dart';
import 'package:nitido/core/services/auto_import/parsing.dart';
import 'package:nitido/core/services/auto_import/profiles/bank_profile.dart';
import 'package:nitido/core/services/auto_import/profiles/bank_profiles_registry.dart';
import 'package:nitido/core/services/auto_import/profiles/generic_llm_profile.dart';
import 'package:nitido/core/services/ai/auto_categorization_service.dart';

/// Central orchestrator that manages capture sources and dispatches events
/// through bank profiles to produce transaction proposals.
///
/// Singleton that:
/// 1. Registers and manages [CaptureSource]s.
/// 2. Merges their event streams.
/// 3. Matches events to [BankProfile]s from the registry.
/// 4. Resolves account IDs by profile's [accountMatchName].
/// 5. Runs deduplication checks.
/// 6. Persists proposals as pending imports.
///
/// Whoever delivers events by itself calls [handleEvent], which tells whether
/// the event is already safe in the database.
class CaptureOrchestrator {
  static final CaptureOrchestrator instance = CaptureOrchestrator._();

  CaptureOrchestrator._();

  /// For testing: create an instance with custom dependencies.
  CaptureOrchestrator.forTesting({
    required AppDB db,
    required PendingImportService pendingImportService,
    required DedupeChecker dedupeChecker,
  }) : _db = db,
       _pendingImportService = pendingImportService,
       _dedupeChecker = dedupeChecker;

  final List<CaptureSource> _sources = [];
  StreamSubscription<RawCaptureEvent>? _subscription;

  /// The channels that this process captures.
  ///
  /// The background service owns the SMS and Binance, so without anything else
  /// said (e.g. from the settings page) the app only listens to notifications.
  Set<CaptureChannel> _channels = {CaptureChannel.notification};

  /// Events are processed one by one: two events of the same movement at the
  /// same time could not see each other.
  Future<void> _lastEvent = Future.value();

  /// Polls of Binance that could not be read, not to repeat them in the
  /// diagnostics every time.
  final Set<int> _reportedApiFailures = {};

  /// LLM fallback parser — called when no regex profile matched a notification
  /// from a known bank sender.
  final _genericLlmFallback = const GenericLlmProfile();

  /// Callback invoked after each successful INSERT of a pending import with
  /// status 'pending' (not duplicate). The int argument is the current count
  /// of proposals to review.
  ///
  /// Used by the background service to trigger local notifications.
  Future<void> Function(int pendingCount)? onNewPendingImport;

  // Dependencies — lazily initialized for the singleton, injected for tests.
  AppDB? _db;
  PendingImportService? _pendingImportService;
  DedupeChecker? _dedupeChecker;

  AppDB get db => _db ?? AppDB.instance;
  PendingImportService get pendingImportService =>
      _pendingImportService ?? PendingImportService.instance;
  DedupeChecker get dedupeChecker => _dedupeChecker ?? DedupeChecker.instance;

  /// Register a capture source to be managed by this orchestrator.
  Future<void> registerSource(CaptureSource source) async {
    if (source is BinanceApiCaptureSource) source.onEvent = handleEvent;
    _sources.add(source);
  }

  /// Start all registered sources and begin processing events.
  Future<void> start() async {
    // Start all sources
    for (final source in _sources) {
      try {
        await source.start();
      } catch (e) {
        debugPrint(
          'CaptureOrchestrator: Failed to start capture source ${source.channel.dbValue}: $e',
        );
      }
    }

    // Idempotency guard: if a previous start() left a live subscription on
    // the merged stream we MUST cancel it before binding a new one. Failing
    // to do so means each event is dispatched to `handleEvent` once per
    // surviving listener — exactly the upstream cause of the observed
    // duplicate INSERT_PATH log pair.
    if (_subscription != null) {
      try {
        await _subscription!.cancel();
      } catch (e) {
        debugPrint(
          'CaptureOrchestrator: error cancelling stale subscription: $e',
        );
      }
      _subscription = null;
    }

    // Merge all event streams
    if (_sources.isNotEmpty) {
      final mergedStream = _sources.length == 1
          ? _sources.first.events
          : _mergeStreams(_sources.map((s) => s.events).toList());

      _subscription = mergedStream.listen(
        handleEvent,
        onError: (error) {
          debugPrint(
            'CaptureOrchestrator: Error in merged capture stream: $error',
          );
        },
      );
    }
  }

  /// Stop all sources and cancel the merged subscription.
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;

    for (final source in _sources) {
      try {
        await source.stop();
      } catch (e) {
        debugPrint(
          'CaptureOrchestrator: Failed to stop capture source ${source.channel.dbValue}: $e',
        );
      }
    }

    // Stop the health monitor too — there is nothing left to watch over.
    try {
      await CaptureHealthMonitor.instance.stop();
    } catch (_) {}
  }

  /// Remove all registered sources (after stopping them).
  Future<void> clearSources() async {
    await stop();
    _sources.clear();
    CaptureHealthMonitor.instance.unbindNotificationSource();
  }

  /// The currently registered sources (read-only view, useful for tests).
  List<CaptureSource> get sources => List.unmodifiable(_sources);

  /// Reads Binance right now, even if this process does not poll it.
  ///
  /// `isActive` is false when the user has not turned Binance on. `added` is the
  /// number of new proposals to review, possible duplicates included, and `error` the first thing that went wrong.
  Future<({bool isActive, int added, Object? error})> pollNow() async {
    final source = await _binanceSource();
    if (source == null) return (isActive: false, added: 0, error: null);

    final before = await pendingImportService.countPending();
    final error = await source.poll();
    final after = await pendingImportService.countPending();

    return (isActive: true, added: after - before, error: error);
  }

  /// Makes the balance of the Binance account match the real one, for accounts
  /// that already had movements or an initial balance written by the user.
  ///
  /// Returns whether there is an account whose balance is now the real one.
  Future<bool> adjustBinanceBalance() async =>
      await (await _binanceSource())?.syncBalance(force: true) ?? false;

  Future<BinanceApiCaptureSource?> _binanceSource() async {
    final registered = _sources.whereType<BinanceApiCaptureSource>();
    if (registered.isNotEmpty) return registered.first;

    if (appStateSettings[SettingKey.autoImportEnabled] != '1' ||
        appStateSettings[SettingKey.binanceApiEnabled] != '1' ||
        !await BinanceCredentialsStore.instance.hasCredentials()) {
      return null;
    }
    return BinanceApiCaptureSource(db: db)..onEvent = handleEvent;
  }

  /// Read user settings and (re-)configure capture sources accordingly.
  ///
  /// Call this:
  /// - At app startup (if autoImportEnabled == true).
  /// - After any toggle change in AutoImportSettingsPage.
  /// - After saving Binance API credentials.
  ///
  /// The [sourceFactory] parameter exists for testing — in production it is null
  /// and real sources are instantiated.
  Future<void> applySettings({
    Future<CaptureSource> Function(CaptureChannel)? sourceFactory,

    /// The channels that this process has to capture. They are remembered for
    /// the next calls without this parameter. See [_channels].
    Set<CaptureChannel>? channels,
  }) async {
    if (channels != null) _channels = channels;

    final autoEnabled = appStateSettings[SettingKey.autoImportEnabled] == '1';

    if (!autoEnabled) {
      await clearSources();
      debugPrint(
        'CaptureOrchestrator: Auto-import disabled — all sources stopped',
      );
      return;
    }

    // Stop current sources before reconfiguring
    await clearSources();

    // SMS source (Android only, or any platform when using sourceFactory for tests)
    final smsEnabled = appStateSettings[SettingKey.smsImportEnabled] == '1';
    final includeSms = _channels.contains(CaptureChannel.sms);
    if (includeSms &&
        smsEnabled &&
        (sourceFactory != null || Platform.isAndroid)) {
      try {
        final CaptureSource smsSource;
        if (sourceFactory != null) {
          smsSource = await sourceFactory(CaptureChannel.sms);
        } else {
          final smsSenders = bankProfilesRegistry
              .where((p) => p.channel == CaptureChannel.sms)
              .expand((p) => p.knownSenders)
              .toSet()
              .toList();
          smsSource = SmsCaptureSource(allowlistSenders: smsSenders);
        }
        if (await smsSource.hasPermission()) {
          await registerSource(smsSource);
        } else {
          debugPrint(
            'CaptureOrchestrator: SMS source enabled but no permission — skipping',
          );
        }
      } catch (e) {
        debugPrint('CaptureOrchestrator: Error creating SMS source: $e');
      }
    }

    // Notification source (Android only, or any platform when using sourceFactory for tests)
    final notifEnabled =
        appStateSettings[SettingKey.notifListenerEnabled] == '1';
    final includeNotif = _channels.contains(CaptureChannel.notification);
    final notifPackages = allowedNotificationPackages();
    if (includeNotif &&
        notifPackages.isNotEmpty &&
        notifEnabled &&
        (sourceFactory != null || Platform.isAndroid)) {
      try {
        final CaptureSource notifSource;
        if (sourceFactory != null) {
          notifSource = await sourceFactory(CaptureChannel.notification);
        } else {
          notifSource = NotificationCaptureSource(
            allowlistPackages: notifPackages.toList(),
          );
        }
        if (await notifSource.hasPermission()) {
          await registerSource(notifSource);
          if (notifSource is NotificationCaptureSource) {
            CaptureHealthMonitor.instance.bindNotificationSource(notifSource);
            // Idempotent — if already running this is a no-op.
            await CaptureHealthMonitor.instance.start();
          }
        } else {
          debugPrint(
            'CaptureOrchestrator: Notification source enabled but no permission — skipping',
          );
        }
      } catch (e) {
        debugPrint(
          'CaptureOrchestrator: Error creating notification source: $e',
        );
      }
    }

    // Binance API source (all platforms)
    final binanceEnabled =
        appStateSettings[SettingKey.binanceApiEnabled] == '1';
    final includeBinance = _channels.contains(CaptureChannel.api);
    if (includeBinance && binanceEnabled) {
      try {
        if (sourceFactory != null) {
          // In test mode, delegate permission check to the source itself
          final binanceSource = await sourceFactory(CaptureChannel.api);
          if (await binanceSource.hasPermission()) {
            await registerSource(binanceSource);
          }
        } else {
          final hasCreds = await BinanceCredentialsStore.instance
              .hasCredentials();
          if (hasCreds) {
            final binanceSource = BinanceApiCaptureSource();
            await registerSource(binanceSource);
          } else {
            debugPrint(
              'CaptureOrchestrator: Binance API enabled but no credentials — skipping',
            );
          }
        }
      } catch (e) {
        debugPrint(
          'CaptureOrchestrator: Error creating Binance API source: $e',
        );
      }
    }

    // Start all registered sources
    if (_sources.isNotEmpty) {
      await start();
      debugPrint(
        'CaptureOrchestrator: Auto-import started with ${_sources.length} source(s): '
        '${_sources.map((s) => s.channel.dbValue).join(', ')}',
      );
    } else {
      debugPrint(
        'CaptureOrchestrator: Auto-import enabled but no sources could be registered',
      );
    }
  }

  /// Processes a raw capture event through the bank profile pipeline.
  ///
  /// Returns whether the event is done: its proposal is in the database, or
  /// there was nothing to save. With `false` it has to be delivered again later.
  /// It never throws.
  Future<bool> handleEvent(RawCaptureEvent event) {
    final result = _lastEvent.then((_) => _process(event));
    _lastEvent = result;
    return result;
  }

  Future<bool> _process(RawCaptureEvent event) async {
    final diagnostic = _buildDiagnosticBase(event);

    try {
      if (event.channel != CaptureChannel.notification) {
        return await _parse(event, diagnostic);
      }

      final fingerprint = NotifFingerprint.from(event);

      if (event.hasRemoved) {
        await FingerprintRegistry.instance.markRemoved(fingerprint);
        _logDiagnostic(
          diagnostic,
          CaptureEventStatus.systemEvent,
          'Usuario borró notif id=${event.nativeNotifId ?? '?'} (hasRemoved)',
        );
        return true;
      }

      if (await _isRepost(event, fingerprint, diagnostic)) return true;

      final isDone = await _parse(event, diagnostic);

      // Only now: a notification that could not be saved is read again when it
      // is posted again
      if (isDone) await FingerprintRegistry.instance.markSeen(fingerprint);

      return isDone;
    } catch (e, stackTrace) {
      debugPrint(
        'CaptureOrchestrator: Error processing event: $e\n$stackTrace',
      );
      _logDiagnostic(
        diagnostic,
        CaptureEventStatus.parsedFailed,
        'Excepción al procesar: ${e.runtimeType}',
      );
      return false;
    }
  }

  /// Something that only one operation has: a time or a long number that is not
  /// a phone.
  static final _operationDetails = RegExp(
    r'\b\d{1,2}:\d{2}\b|(?<!\d)(?!04\d{9}(?!\d))\d{8,}',
  );

  /// Whether Android has posted again a notification that was already read.
  Future<bool> _isRepost(
    RawCaptureEvent event,
    NotifFingerprint fingerprint,
    CaptureEvent diagnostic,
  ) async {
    final registry = FingerprintRegistry.instance;
    final seen = await registry.lookup(fingerprint);
    if (seen == null) return false;

    // With another id, the same text could be another payment of the same
    // amount. The dedupe step decides about those.
    final isSameNotification =
        event.nativeNotifId != null &&
        event.nativeNotifPostTime != null &&
        seen.stable == fingerprint.stable;
    if (!isSameNotification && !_operationDetails.hasMatch(event.rawText)) {
      return false;
    }

    await registry.markSeen(fingerprint);
    _logDiagnostic(
      diagnostic,
      CaptureEventStatus.duplicate,
      '${isSameNotification ? 'Repost exacto de notif previa' : 'Contenido idéntico'} '
      '(ocurrencias=${seen.occurrences + 1}) · '
      'Primera vez: ${_relativeAgo(seen.firstSeen)}',
    );
    return true;
  }

  Future<bool> _parse(RawCaptureEvent event, CaptureEvent diagnostic) async {
    // Binance reports the same movements in every poll
    if (event.channel != CaptureChannel.api) {
      _logDiagnostic(
        diagnostic,
        CaptureEventStatus.received,
        'Notificación recibida',
      );
    }

    final profiles = bankProfilesRegistry.where(
      (profile) =>
          profile.channel == event.channel &&
          profile.knownSenders.contains(event.sender),
    );
    final enabledProfiles = profiles
        .where((p) => UserSettingService.instance.isProfileEnabled(p.profileId))
        .toList();
    final aiReadsSender =
        event.channel == CaptureChannel.notification &&
        isAiParserEnabled &&
        (enabledProfiles.isNotEmpty ||
            aiParsedPackages().contains(event.sender));

    if (enabledProfiles.isEmpty && !aiReadsSender) {
      _logDiagnostic(
        diagnostic,
        CaptureEventStatus.filteredOut,
        profiles.isEmpty
            ? '"${event.sender}" no tiene un perfil activo'
            : 'Perfil "${profiles.first.bankName}" está desactivado en ajustes',
      );
      return true;
    }

    for (final profile in enabledProfiles) {
      final result = await profile.tryParseWithDetails(event, accountId: null);

      if (result.transaction case final proposal?) {
        await _save(
          proposal,
          bankName: profile.accountMatchName,
          diagnostic: diagnostic.copyWith(matchedProfile: profile.bankName),
        );
        return true;
      }

      if (event.channel != CaptureChannel.api ||
          _reportedApiFailures.add(event.rawText.hashCode)) {
        _logDiagnostic(
          diagnostic.copyWith(matchedProfile: profile.bankName),
          CaptureEventStatus.parsedFailed,
          result.failureReason ?? 'El perfil no pudo extraer una transacción',
        );
      }
      if (result.understood) return true;
    }

    // Only what no parser understood goes to the AI, if the user allows it
    return !aiReadsSender ||
        !canBeSentToAi(event.rawText) ||
        await _parseWithAi(event, diagnostic);
  }

  Future<bool> _parseWithAi(
    RawCaptureEvent event,
    CaptureEvent diagnostic,
  ) async {
    final result = await _genericLlmFallback.tryParseWithDetails(
      event,
      accountId: null,
    );

    if (result.transaction case final proposal?) {
      final bankName = result.resolvedBankName ?? '';
      await _save(
        proposal,
        bankName: bankName,
        diagnostic: diagnostic.copyWith(
          matchedProfile: '$bankName (${_genericLlmFallback.bankName})',
        ),
      );
      return true;
    }

    _logDiagnostic(
      diagnostic.copyWith(matchedProfile: _genericLlmFallback.bankName),
      CaptureEventStatus.parsedFailed,
      'IA: ${result.failureReason ?? 'no se pudo extraer transacción'}',
    );
    return !result.canRetry;
  }

  /// Saves the proposal unless it is already in the app. It throws if it could
  /// not be saved.
  Future<void> _save(
    TransactionProposal parsed, {
    required String bankName,
    required CaptureEvent diagnostic,
  }) async {
    final proposal = parsed.copyWith(
      accountId: await _resolveAccountId(bankName, parsed.currencyId),
    );
    diagnostic = diagnostic.copyWith(
      parsedAmount: proposal.amount,
      parsedCurrency: proposal.currencyId,
    );

    var dedupe = await dedupeChecker.check(proposal);
    var isSaved = false;

    if (dedupe != DedupeResult.duplicate) {
      final status = dedupe == DedupeResult.unique
          ? TransactionProposalStatus.pending
          : TransactionProposalStatus.duplicate;

      isSaved = await _insert(proposal, status);

      // There is a row with this reference. Another process may have just saved
      // it, or it may be of another movement: banks use them again.
      if (!isSaved) dedupe = await dedupeChecker.check(proposal);

      if (!isSaved && dedupe != DedupeResult.duplicate) {
        isSaved = await _insert(
          proposal.copyWith(
            bankRef:
                '${proposal.bankRef}@${proposal.date.toIso8601String()}'
                '/${proposal.type.databaseValue}${proposal.amount}',
          ),
          status,
        );
      }
    }

    if (!isSaved) {
      if (proposal.channel != CaptureChannel.api) {
        _logDiagnostic(
          diagnostic,
          CaptureEventStatus.duplicate,
          'Ya estaba guardada',
        );
      }
      return;
    }

    try {
      CaptureHealthMonitor.instance.markSuccess();
    } catch (_) {}

    if (dedupe == DedupeResult.suspicious) {
      _logDiagnostic(
        diagnostic,
        CaptureEventStatus.duplicate,
        'Posible duplicado: queda en la bandeja para revisar',
      );
      return;
    }

    _logDiagnostic(
      diagnostic,
      CaptureEventStatus.parsedSuccess,
      proposal.accountId == null
          ? 'Parseada OK — sin cuenta asociada'
          : 'Parseada OK — propuesta creada',
    );

    unawaited(_suggestCategory(proposal));

    try {
      await onNewPendingImport?.call(await pendingImportService.countPending());
    } catch (e) {
      debugPrint('CaptureOrchestrator: onNewPendingImport error: $e');
    }
  }

  /// Returns false if there is already a row with the same reference.
  Future<bool> _insert(
    TransactionProposal proposal,
    TransactionProposalStatus status,
  ) async {
    // Another process can have the database locked for a moment
    for (var attempt = 1; ; attempt++) {
      try {
        final rowId = await pendingImportService.insertPendingImport(
          proposal.toCompanion(status: status),
        );
        return rowId != null;
      } catch (_) {
        if (attempt == 3) rethrow;
        await Future<void>.delayed(Duration(milliseconds: 100 * attempt));
      }
    }
  }

  /// Asks the AI for a category once the proposal is safe, however long it
  /// takes.
  Future<void> _suggestCategory(TransactionProposal proposal) async {
    if (proposal.proposedCategoryId != null ||
        mayHaveSecret(proposal.rawText)) {
      return;
    }

    try {
      final suggestion = await AutoCategorizationService.instance.suggest(
        proposal: proposal,
      );
      if (suggestion != null) {
        await pendingImportService.suggestCategory(
          proposal.id,
          suggestion.categoryId,
        );
      }
    } catch (e) {
      debugPrint('CaptureOrchestrator: category suggestion error: $e');
    }
  }

  /// Build the baseline diagnostic record for [event] with status `received`.
  CaptureEvent _buildDiagnosticBase(RawCaptureEvent event) {
    final isNotif = event.channel == CaptureChannel.notification;
    final rawText = event.rawText;
    final newlineIdx = rawText.indexOf('\n');
    String? title;
    String content = rawText;
    if (isNotif && newlineIdx > 0) {
      title = rawText.substring(0, newlineIdx).trim();
      content = rawText.substring(newlineIdx + 1).trim();
    }

    final CaptureEventSource source;
    switch (event.channel) {
      case CaptureChannel.notification:
        source = CaptureEventSource.notification;
        break;
      case CaptureChannel.sms:
        source = CaptureEventSource.sms;
        break;
      case CaptureChannel.api:
        source = CaptureEventSource.api;
        break;
      case CaptureChannel.receiptImage:
        source = CaptureEventSource.receiptImage;
        break;
      case CaptureChannel.voice:
        source = CaptureEventSource.voice;
        break;
    }

    return CaptureEvent(
      id: generateUUID(),
      timestamp: event.receivedAt,
      source: source,
      packageName: isNotif ? event.sender : null,
      sender: isNotif ? null : event.sender,
      title: title,
      content: content,
      status: CaptureEventStatus.received,
      reason: '',
    );
  }

  /// Human-readable "X time ago" for the diagnostic reason strings.
  String _relativeAgo(DateTime ts) {
    final diff = DateTime.now().difference(ts);
    if (diff.inSeconds < 60) return 'hace <1min';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes}min';
    if (diff.inHours < 24) return 'hace ${diff.inHours}h';
    return 'hace ${diff.inDays}d';
  }

  /// Logs a step of the event described by [base].
  void _logDiagnostic(
    CaptureEvent base,
    CaptureEventStatus status,
    String reason,
  ) {
    try {
      CaptureEventLog.instance.log(
        base.copyWith(id: generateUUID(), status: status, reason: reason),
      );
    } catch (e) {
      debugPrint('CaptureOrchestrator: failed to log diagnostic: $e');
    }
  }

  /// Looks for the open account of a bank in the given currency.
  ///
  /// The name can also start with the one of the bank ("Banco de Venezuela
  /// Nómina"), but only if there is a single one like that. When it returns
  /// `null`, the user chooses the account in the review.
  Future<String?> _resolveAccountId(String bankName, String currency) async {
    final name = bankName.trim().toLowerCase();
    if (name.isEmpty) return null;

    final accounts = await (db.select(
      db.accounts,
    )..where((a) => a.closingDate.isNull())).get();
    final candidates = accounts
        .where((a) => a.currencyId.toUpperCase() == currency.toUpperCase())
        .where((a) => a.name.trim().toLowerCase().startsWith(name))
        .toList();

    final exact = candidates.where((a) => a.name.trim().toLowerCase() == name);
    if (exact.isNotEmpty) return exact.first.id;

    return candidates.length == 1 ? candidates.single.id : null;
  }

  /// Merge multiple streams into one. Uses StreamGroup-like behavior.
  Stream<T> _mergeStreams<T>(List<Stream<T>> streams) {
    final controller = StreamController<T>.broadcast();
    final subscriptions = <StreamSubscription<T>>[];

    for (final stream in streams) {
      subscriptions.add(
        stream.listen(controller.add, onError: controller.addError),
      );
    }

    controller.onCancel = () async {
      for (final sub in subscriptions) {
        await sub.cancel();
      }
    };

    return controller.stream;
  }
}
