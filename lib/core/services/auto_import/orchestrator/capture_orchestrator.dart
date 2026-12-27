import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/core/services/auto_import/allowed_packages.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/capture/binance_api_capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';
import 'package:nitido/core/services/auto_import/capture/notification_capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:nitido/core/services/auto_import/capture/models/capture_event.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/dedupe/notif_fingerprint.dart';
import 'package:nitido/core/services/auto_import/parsing.dart';
import 'package:nitido/core/services/auto_import/profiles/bank_profile.dart';
import 'package:nitido/core/services/auto_import/profiles/bank_profiles_registry.dart';
import 'package:nitido/core/services/auto_import/profiles/generic_llm_profile.dart';
import 'package:nitido/core/services/auto_import/profiles/movement_text.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';
import 'package:nitido/core/services/auto_import/secret_codes.dart';
import 'package:nitido/core/services/auto_import/supported_banks.dart';
import 'package:nitido/core/services/ai/auto_categorization_service.dart';

/// Central orchestrator that manages capture sources and dispatches events
/// through bank profiles to produce transaction proposals.
///
/// Singleton that:
/// 1. Registers and manages [CaptureSource]s, which deliver to [handleEvent].
/// 2. Matches events to [BankProfile]s from the registry.
/// 3. Resolves account IDs by profile's [accountMatchName].
/// 4. Runs deduplication checks.
/// 5. Persists proposals as pending imports.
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

  /// Events are processed one by one: two events of the same movement at the
  /// same time could not see each other.
  Future<void> _lastEvent = Future.value();

  /// Polls of Binance that could not be read, not to repeat them in the
  /// diagnostics every time.
  final Set<int> _reportedApiFailures = {};

  /// LLM fallback parser — called when no regex profile matched a notification
  /// from a known bank sender.
  final _genericLlmFallback = const GenericLlmProfile();

  /// Callback invoked once a source has delivered everything, if there are new
  /// proposals with status 'pending' (not duplicate). The int argument is the
  /// current count of proposals to review.
  ///
  /// Also with 0, when there is nothing left to review.
  Future<void> Function(int pendingCount)? onNewPendingImport;

  bool _hasNewProposals = false;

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
    // What was already waiting for its turn is not read if the user turns the
    // source off. It is not done: it can be delivered again if it comes back.
    source.onEvent = (event) =>
        _enqueue(event, isActive: () => _sources.contains(source));
    source.onIdle = _onSourceIdle;
    _sources.add(source);
  }

  /// Stops and removes all the sources.
  Future<void> clearSources() async {
    final sources = [..._sources];
    _sources.clear();
    for (final source in sources) {
      await source.stop();
    }
  }

  /// Completes when what is being read is saved or given up.
  Future<void> waitForReading() =>
      _lastEvent.then((_) {}, onError: (Object _) {});

  /// The app is not visible: the notifications go on, but Binance waits.
  void pause() =>
      _sources.whereType<BinanceApiCaptureSource>().forEach((s) => s.pause());

  /// Delivers what the listener has left in its queue.
  Future<void> readNotifications() async {
    for (final source in _sources.whereType<NotificationCaptureSource>()) {
      await source.readQueue();
    }
  }

  /// The currently registered sources (read-only view, useful for tests).
  List<CaptureSource> get sources => List.unmodifiable(_sources);

  /// Reads Binance right now.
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

  /// Whether the app is reading Binance, so it keeps its balance.
  Future<bool> get isReadingBinance async =>
      _sources.any((source) => source is BinanceApiCaptureSource) ||
      await _hasBinance;

  Future<BinanceApiCaptureSource?> _binanceSource() async {
    final registered = _sources.whereType<BinanceApiCaptureSource>();
    if (registered.isNotEmpty) return registered.first;

    if (!await _hasBinance) return null;

    return BinanceApiCaptureSource(db: db)
      ..onEvent = handleEvent
      ..onIdle = _onSourceIdle;
  }

  /// Without its profile, the movements would be read but not saved.
  Future<bool> get _hasBinance async =>
      appStateSettings[SettingKey.autoImportEnabled] == '1' &&
      appStateSettings[SettingKey.binanceApiEnabled] == '1' &&
      UserSettingService.instance.isProfileEnabled('binance_api') &&
      await BinanceCredentialsStore.instance.hasCredentials();

  /// Leaves running only the sources that the user has turned on. The ones that
  /// were already running go on, and look for something new.
  ///
  /// It does not wait for what they read: with the AI it can take minutes, and
  /// the user may want to turn it off in the meantime. With [isNewBinanceKey],
  /// Binance does not wait for its next turn.
  ///
  /// The app calls it through `AutoImportController`.
  Future<void> applySettings({bool isNewBinanceKey = false}) async {
    final packages = allowedNotificationPackages();
    final smsSenders = allowedSmsSenders();
    await _use(
      NativeCapture.isSupported &&
          (packages.isNotEmpty || smsSenders.isNotEmpty),
      NotificationCaptureSource.new,
    );
    try {
      await NativeCapture.instance.configure(
        packages: packages,
        smsSenders: smsSenders,
      );
    } catch (e) {
      debugPrint('CaptureOrchestrator: error configuring the listener: $e');
    }

    BinanceApiCaptureSource newBinance() => BinanceApiCaptureSource(db: db);
    if (isNewBinanceKey) await _use(false, newBinance);
    await _use(await _hasBinance, newBinance);

    for (final source in [..._sources]) {
      unawaited(
        source.start().catchError(
          (Object e) => debugPrint(
            'CaptureOrchestrator: error in ${source.runtimeType}: '
            '${e.runtimeType}',
          ),
        ),
      );
    }
  }

  Future<void> _onSourceIdle(bool isAllDone) async {
    try {
      final hasNew = _hasNewProposals;
      _hasNewProposals = false;

      final count = await pendingImportService.countPending();
      // The listener may have told about something that was not a movement
      if (hasNew || (count == 0 && isAllDone)) {
        await onNewPendingImport?.call(count);
      }
    } catch (e) {
      debugPrint('CaptureOrchestrator: onNewPendingImport error: $e');
    }
  }

  Future<void> _use<T extends CaptureSource>(
    bool isWanted,
    T Function() create,
  ) async {
    final current = _sources.whereType<T>().firstOrNull;

    if (isWanted && current == null) await registerSource(create());
    if (!isWanted && current != null) {
      _sources.remove(current);
      await current.stop();
    }
  }

  /// Processes a raw capture event through the bank profile pipeline.
  ///
  /// Returns whether the event is done: its proposal is in the database, or
  /// there was nothing to save. With `false` it has to be delivered again later.
  /// It never throws.
  Future<bool> handleEvent(RawCaptureEvent event) =>
      _enqueue(event, isActive: () => true);

  Future<bool> _enqueue(
    RawCaptureEvent event, {
    required bool Function() isActive,
  }) {
    final result = _lastEvent.then(
      (_) async => isActive() && await _process(event),
    );
    _lastEvent = result;
    return result;
  }

  Future<bool> _process(RawCaptureEvent event) async {
    final diagnostic = _buildDiagnosticBase(event);

    try {
      if (event.channel == CaptureChannel.api) {
        return await _parse(event, diagnostic);
      }

      // The listener of Android has already done it, but what is in its queue
      // may come from an older version
      final text = withoutCodes(event.rawText);
      if (text == null) {
        _logDiagnostic(
          diagnostic,
          CaptureEventStatus.filteredOut,
          'Es una clave o un código: no se guarda',
        );
        return true;
      }
      event = event.withText(text);

      if (event.channel != CaptureChannel.notification) {
        return await _parse(event, diagnostic);
      }

      final registry = FingerprintRegistry.instance;
      final fingerprint = NotifFingerprint.from(event);
      if (await registry.lookup(fingerprint) case final seen?
          when event.nativeNotifId != null &&
              event.nativeNotifPostTime != null) {
        await registry.markSeen(fingerprint);
        _logDiagnostic(
          diagnostic,
          CaptureEventStatus.duplicate,
          'Repost exacto de notif previa (ocurrencias=${seen.occurrences + 1})'
          ' · Primera vez: ${_relativeAgo(seen.firstSeen)}',
        );
        return true;
      }

      final isDone = await _parse(
        event,
        diagnostic,
        isRepeated:
            _operationDetails.hasMatch(event.rawText) &&
            await registry.hasSameContent(fingerprint),
      );

      // Only now: a notification that could not be saved is read again when it
      // is posted again
      if (isDone) await registry.markSeen(fingerprint);

      return isDone;
    } catch (e, stackTrace) {
      debugPrint(
        // The message can have the text of the bank
        'CaptureOrchestrator: Error processing event: ${e.runtimeType}\n'
        '$stackTrace',
      );
      _logDiagnostic(
        diagnostic,
        CaptureEventStatus.parsedFailed,
        'Excepción al procesar: ${e.runtimeType}',
      );
      return false;
    }
  }

  /// Something that only one operation should have: a time or a long number that
  /// is not a phone. The same text again is probably the same movement. Without
  /// them, the dedupe step decides.
  static final _operationDetails = RegExp(
    r'\b\d{1,2}:\d{2}\b|(?<!\d)(?!04\d{9}(?!\d))\d{8,}',
  );

  Future<bool> _parse(
    RawCaptureEvent event,
    CaptureEvent diagnostic, {
    bool isRepeated = false,
  }) async {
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
      // Binance is read again from here if the user turns its profile on
      return profiles.isEmpty || event.channel != CaptureChannel.api;
    }

    for (final profile in enabledProfiles) {
      final result = await profile.tryParseWithDetails(event, accountId: null);

      if (result.transaction case final proposal?) {
        await _save(
          proposal,
          bankName: profile.accountMatchName,
          diagnostic: diagnostic.copyWith(matchedProfile: profile.bankName),
          isRepeated: isRepeated,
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
    if (!aiReadsSender) return true;
    if (canBeSentToAi(event.rawText)) {
      final isDone = await _parseWithAi(event, diagnostic, isRepeated);
      if (isDone != null) return isDone;
    }

    if (MovementText.guess(event) case final guess?) {
      await _save(
        guess,
        bankName:
            enabledProfiles.firstOrNull?.accountMatchName ??
            kPackageToDisplayName[event.sender] ??
            '',
        diagnostic: diagnostic,
        isRepeated: isRepeated,
      );
    }
    return true;
  }

  /// Returns null if the AI could not read the text and will not do it later.
  Future<bool?> _parseWithAi(
    RawCaptureEvent event,
    CaptureEvent diagnostic,
    bool isRepeated,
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
        isRepeated: isRepeated,
      );
      return true;
    }

    _logDiagnostic(
      diagnostic.copyWith(matchedProfile: _genericLlmFallback.bankName),
      CaptureEventStatus.parsedFailed,
      'IA: ${result.failureReason ?? 'no se pudo extraer transacción'}',
    );
    if (result.understood) return true;
    return result.canRetry && !event.isLastAttempt ? false : null;
  }

  /// Saves the proposal unless it is already in the app. It throws if it could
  /// not be saved.
  Future<void> _save(
    TransactionProposal parsed, {
    required String bankName,
    required CaptureEvent diagnostic,
    required bool isRepeated,
  }) async {
    final proposal = await _withAccounts(parsed, bankName);
    diagnostic = diagnostic.copyWith(
      parsedAmount: proposal.amount,
      parsedCurrency: proposal.currencyId,
    );

    var dedupe = await dedupeChecker.check(proposal);
    var isSaved = false;

    // It is another notification with the same text. Only a reference makes it
    // the same movement for sure.
    if (isRepeated &&
        (dedupe == DedupeResult.unique || proposal.bankRef == null)) {
      dedupe = DedupeResult.suspicious;
    }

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

    _hasNewProposals = true;
    unawaited(_suggestCategory(proposal));
  }

  /// The proposal with the accounts that can be guessed from its bank.
  ///
  /// What was learned about the payee is not put here: the SMS and the
  /// notification of a payment must keep the same account to be recognized. The
  /// review and the batch propose it.
  Future<TransactionProposal> _withAccounts(
    TransactionProposal parsed,
    String bankName,
  ) async {
    if (parsed.sender == kP2pSender) {
      final order = P2pOrder.tryParse(parsed.rawText);
      if (order != null) return _asTransfer(parsed, order);
    }

    return parsed.copyWith(
      accountId: await _resolveAccountId(bankName, parsed.currencyId),
    );
  }

  /// A P2P order moves money between two accounts of the user: it is proposed as
  /// a transfer. The one of the bank is only guessed if there is a single
  /// account in the currency of the order.
  Future<TransactionProposal> _asTransfer(
    TransactionProposal parsed,
    P2pOrder order,
  ) async {
    final binance = await _resolveAccountId('Binance', 'USD');
    final bank = await _onlyAccountIn(order.fiat, except: binance);

    return parsed.copyWith(
      type: TransactionType.transfer,
      accountId: order.isSale ? binance : bank,
      amount: order.isSale ? parsed.amount : order.total,
      currencyId: order.isSale ? parsed.currencyId : order.fiat,
      receivingAccountId: order.isSale ? bank : binance,
      valueInDestiny: order.isSale
          ? order.total
          : order.isDollar
          ? order.cryptoAmount
          : null,
    );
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
  /// takes. Not when the app already knows it from what the user did before.
  Future<void> _suggestCategory(TransactionProposal proposal) async {
    if (proposal.proposedCategoryId != null ||
        proposal.type == TransactionType.transfer ||
        mayHaveSecret(proposal.rawText)) {
      return;
    }

    try {
      final learned = proposal.counterpartyName == null
          ? null
          : (await LearnedChoices(db).load()).find(
              type: proposal.type,
              counterparty: proposal.counterpartyName,
              currencyId: proposal.currencyId,
              sender: proposal.sender,
              rawText: proposal.rawText,
            );
      if (learned?.categoryId != null) return;

      // Nothing of a hidden account leaves the phone while it is locked
      if (await _isHidden(proposal.accountId)) return;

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

  Future<bool> _isHidden(String? accountId) async {
    if (accountId == null) return false;
    final account = await (db.select(
      db.accounts,
    )..where((a) => a.id.equals(accountId))).getSingleOrNull();
    return account != null && HiddenModeService.instance.isHidden(account);
  }

  /// Build the baseline diagnostic record for [event] with status `received`.
  CaptureEvent _buildDiagnosticBase(RawCaptureEvent event) {
    final isNotif = event.channel == CaptureChannel.notification;

    final CaptureEventSource source;
    switch (event.channel) {
      case CaptureChannel.notification:
        source = CaptureEventSource.notification;
        break;
      case CaptureChannel.sms:
        source = CaptureEventSource.sms;
        break;
      case CaptureChannel.api:
      // What an AI writes is not captured: it never gets here
      case CaptureChannel.ai:
      case CaptureChannel.unknown:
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
        base.copyWith(
          id: generateUUID(),
          timestamp: DateTime.now(),
          status: status,
          reason: reason,
        ),
      );
    } catch (e) {
      debugPrint('CaptureOrchestrator: failed to log diagnostic: $e');
    }
  }

  Future<String?> _onlyAccountIn(String currency, {String? except}) async {
    final accounts = await (db.select(
      db.accounts,
    )..where((a) => a.closingDate.isNull())).get();
    final candidates = accounts.where(
      (a) => a.id != except && a.currencyId.toUpperCase() == currency,
    );
    return candidates.length == 1 ? candidates.first.id : null;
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
}
