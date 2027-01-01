import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:nitido/app/chat/models/chat_card_dispatcher.dart';
import 'package:nitido/app/chat/models/chat_card_payload.dart';
import 'package:nitido/app/chat/models/chat_text_sanitizer.dart';
import 'package:nitido/app/chat/theme/nitido_ai_tokens.dart';
import 'package:nitido/app/chat/widgets/ai_bubble.dart';
import 'package:nitido/app/chat/widgets/cards/account_pick_card.dart';
import 'package:nitido/app/chat/widgets/cards/balance_card.dart';
import 'package:nitido/app/chat/widgets/cards/expense_card.dart';
import 'package:nitido/app/chat/widgets/chat_empty_state.dart';
import 'package:nitido/app/chat/widgets/chat_input_bar.dart';
import 'package:nitido/app/chat/widgets/suggest_chips.dart';
import 'package:nitido/app/chat/widgets/typing_dots.dart';
import 'package:nitido/app/chat/widgets/user_bubble.dart';
import 'package:nitido/app/chat/widgets/nitido_ai_markdown.dart';
import 'package:nitido/app/chat/widgets/nitido_ai_orb.dart';
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/app/transactions/voice_input/voice_record_overlay.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/services/ai/agents/agent_run_result.dart';
import 'package:nitido/core/services/ai/agents/nitido_ai_agent.dart';
import 'package:nitido/core/services/ai/ai_error_message.dart';
import 'package:nitido/core/services/ai/tools/ai_tool.dart';
import 'package:nitido/core/services/ai/tools/transaction_draft.dart';
import 'package:nitido/core/services/voice/voice_permission_dialog.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The chat with the AI.
class NitidoChatPage extends StatefulWidget {
  const NitidoChatPage({super.key});

  @override
  State<NitidoChatPage> createState() => _NitidoChatPageState();
}

/// The conversation starts over when the Hidden Mode locks: what was said may be
/// of the accounts that have to be hidden now, and it would be shown, and sent
/// again with the next question.
class _NitidoChatPageState extends State<NitidoChatPage> {
  var _locks = 0;
  late final StreamSubscription<bool> _lockChanges;

  @override
  void initState() {
    super.initState();
    _lockChanges = HiddenModeService.instance.isLockedStream
        .skip(1)
        .where((isLocked) => isLocked)
        .listen((_) => setState(() => _locks++));
  }

  @override
  void dispose() {
    _lockChanges.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Conversation(key: ValueKey(_locks));
}

class _Conversation extends StatefulWidget {
  const _Conversation({super.key});

  @override
  State<_Conversation> createState() => _ConversationState();
}

/// Once it is disposed, what arrives of a request is ignored.
class _ConversationState extends State<_Conversation> {
  final _messages = <_ChatMessage>[];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _inputFocus = FocusNode();
  final _agent = NitidoAiAgent();
  final _cardDispatcher = const ChatCardDispatcher();

  bool _isSending = false;
  bool _isUsingTools = false;

  /// What happened with the transactions approved during the current request,
  /// which can ask for approval several times
  bool _hasSaved = false;
  bool _hasFailedToSave = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  Future<void> _onMicTap() async {
    if (_isSending) return;
    final t = Translations.of(context).nitido_ai;

    final outcome = await ensureMicPermissionWithExplainer(context);
    if (outcome != VoicePermissionOutcome.granted) {
      if (outcome == VoicePermissionOutcome.denied && mounted) {
        showMicPermissionDeniedSnackbar(context);
      }
      return;
    }
    if (!mounted) return;

    final transcript = await showVoiceRecordOverlay(context, locale: 'es_VE');
    if (!mounted) return;
    if (transcript == null) return;

    final trimmed = transcript.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.voice_empty_transcript)));
      return;
    }

    _controller.text = trimmed;
    await _sendToAgent(userText: trimmed);
  }

  Future<void> _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return Future.value();
    return _sendToAgent(userText: text);
  }

  Future<void> _sendToAgent({required String userText}) async {
    _controller.clear();
    _hasSaved = false;
    _hasFailedToSave = false;

    setState(() {
      _isSending = true;
      _isUsingTools = false;
      _messages.add(_ChatMessage(role: 'user', text: userText));
      _messages.add(const _ChatMessage(role: 'assistant', text: ''));
    });
    _scrollToBottom();

    try {
      final said = _messages.where((m) => m.text.isNotEmpty && !m.isError);
      final history = said
          .skip(max(0, said.length - 12))
          // Some providers reject a conversation that the assistant starts
          .skipWhile((m) => m.role != 'user')
          .map((m) => <String, dynamic>{'role': m.role, 'content': m.text})
          .toList();

      final result = await _agent.run(
        history: history,
        onTextChunk: _appendChunkToLastAssistant,
      );

      await _handleAgentResult(result);
    } catch (e) {
      debugPrint('[nitido_CHAT] request failed: $e');
      _showNoAnswer();
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
          _isUsingTools = false;
        });
        _scrollToBottom();
      }
    }
  }

  /// Live token-by-token append for the last assistant bubble. Wired into
  /// the agent's `onTextChunk` so the UI renders the model's reply as it
  /// arrives — no second HTTP roundtrip needed.
  void _appendChunkToLastAssistant(String chunk) {
    if (!mounted || chunk.isEmpty) return;
    setState(() {
      if (_messages.isEmpty || _messages.last.role != 'assistant') {
        _messages.add(_ChatMessage(role: 'assistant', text: chunk));
        return;
      }
      final last = _messages.removeLast();
      _messages.add(
        _ChatMessage(
          role: last.role,
          text: '${last.text}$chunk',
          kind: last.kind,
          card: last.card,
        ),
      );
    });
    _scrollToBottom();
  }

  Future<void> _handleAgentResult(AgentRunResult result) async {
    if (!mounted) return;
    final t = Translations.of(context).nitido_ai;

    switch (result.status) {
      case AgentRunStatus.finalText:
        // The text was streamed live via `onTextChunk` while the request was
        // in flight. The placeholder bubble already holds the full answer; we
        // just need to (a) try to append a structured card if a tool ran in
        // a previous loop iteration, and (b) cover the edge case where the
        // model returned no content.
        final hasCard = await _maybeAppendCardFromMessages(result.messages);
        if (!hasCard && _messages.last.text.trim().isEmpty) {
          if (result.finalText?.trim().isNotEmpty == true) {
            _replaceLastAssistant(result.finalText!);
          } else {
            _showNoAnswer();
          }
        }
      case AgentRunStatus.needsApproval:
        await _handleApprovals(result);
      case AgentRunStatus.loopCapReached:
        _showNoAnswer(message: t.chat_error_loop_cap);
      case AgentRunStatus.proposal:
        _replaceLastAssistant(
          result.finalText?.isNotEmpty == true
              ? result.finalText!
              : t.voice_save_success_manual,
        );
      case AgentRunStatus.error:
        // Log the diagnostic code so we can correlate stuck-bubble reports
        // with provider hiccups (invalid tool args, dispatch crash, empty
        // stream) without surfacing the raw code to the user.
        debugPrint(
          '[nitido_CHAT] agent run returned error code='
          '${result.error ?? 'unknown'}',
        );
        _showNoAnswer(code: result.error);
    }
  }

  /// Returns whether a card was added.
  Future<bool> _maybeAppendCardFromMessages(
    List<Map<String, dynamic>> messages,
  ) async {
    try {
      Map<String, dynamic>? lastAssistantWithCalls;
      Map<String, dynamic>? lastToolMsg;
      for (final m in messages.reversed) {
        if (lastToolMsg == null && m['role'] == 'tool') {
          lastToolMsg = m;
          continue;
        }
        if (lastToolMsg != null &&
            m['role'] == 'assistant' &&
            m['tool_calls'] is List &&
            (m['tool_calls'] as List).isNotEmpty) {
          lastAssistantWithCalls = m;
          break;
        }
      }

      if (lastToolMsg == null || lastAssistantWithCalls == null) {
        return false;
      }

      final callId = lastToolMsg['tool_call_id']?.toString();
      final calls = lastAssistantWithCalls['tool_calls'] as List;
      Map<String, dynamic>? matchedCall;
      for (final c in calls.cast<Map<String, dynamic>>()) {
        if (c['id']?.toString() == callId) {
          matchedCall = c;
          break;
        }
      }
      matchedCall ??= calls.first as Map<String, dynamic>;

      final fn = matchedCall['function'] as Map<String, dynamic>?;
      final toolName = (fn?['name'] as String?) ?? '';
      if (toolName.isEmpty) return false;

      Map<String, dynamic> args = <String, dynamic>{};
      final argsJson = fn?['arguments']?.toString();
      if (argsJson != null && argsJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(argsJson);
          if (decoded is Map<String, dynamic>) args = decoded;
        } catch (_) {}
      }

      final rawJson = lastToolMsg['content']?.toString() ?? '';
      final payload = await _cardDispatcher.fromToolResult(
        toolName: toolName,
        args: args,
        rawJson: rawJson,
      );
      if (payload == null || !mounted) return false;

      setState(() {
        String? intro;
        if (_messages.isNotEmpty &&
            _messages.last.role == 'assistant' &&
            _messages.last.kind == ChatMessageKind.text) {
          final prev = _messages.removeLast();
          final sanitized = stripRedundantStructuredText(prev.text);
          if (sanitized.isNotEmpty && sanitized.length <= 200) {
            intro = sanitized;
          }
        }
        _messages.add(
          _ChatMessage(
            role: 'assistant',
            text: intro ?? '',
            kind: ChatMessageKind.card,
            card: payload,
          ),
        );
      });
      _scrollToBottom();
      return true;
    } catch (e, st) {
      debugPrint('[nitido_CHAT_CARDS] dispatch failed: $e\n$st');
      return false;
    }
  }

  void _onAccountPickTap(String accountId) {
    // Reuse the standard send path so the agent sees a normal user turn.
    _sendToAgent(userText: 'Usa la cuenta $accountId');
  }

  // Chips after data cards auto-send (vs empty-state cards which pre-fill):
  // data-card chips are terse follow-ups; pre-fill would add friction.
  void _onChipTap(String prompt) {
    if (_isSending) return;
    _sendToAgent(userText: prompt);
  }

  List<String> _chipsFor(ChatCardPayload payload) {
    return switch (payload) {
      ExpensePayload() => const [
        'Compara con mes pasado',
        '¿Dónde puedo recortar?',
        'Top 3 categorías',
      ],
      BalancePayload() => const [
        'Detalle por cuenta',
        'Proyección a fin de mes',
        '¿Cuánto puedo ahorrar?',
      ],
      AccountPickPayload() => const <String>[],
    };
  }

  Widget _buildCard(ChatCardPayload payload) {
    return switch (payload) {
      ExpensePayload() => ExpenseCard(payload),
      BalancePayload() => BalanceCard(payload),
      AccountPickPayload() => AccountPickCard(
        payload,
        onTap: _onAccountPickTap,
      ),
    };
  }

  Future<void> _handleApprovals(AgentRunResult result) async {
    // Render the "consultando tus datos" indicator while tools are pending.
    if (mounted) setState(() => _isUsingTools = true);

    final messages = List<Map<String, dynamic>>.from(result.messages);

    for (final pending in result.pendingApprovals) {
      if (!mounted) return;
      final approved = await showToolApprovalSheet(
        context,
        draft: pending.draft,
      );

      final String content;
      if (approved == true) {
        final saved = await _agent.profile.toolRegistry.commit(
          pending.toolName,
          pending.draft,
        );
        saved is AiToolResultOk ? _hasSaved = true : _hasFailedToSave = true;
        content = saved.toModelJson();
        // The conversation may have started over while the sheet was open.
        // Without saying it, the user would ask for the same again.
        if (!mounted) {
          saved is AiToolResultOk
              ? NitidoSnackbar.success(SnackbarParams(t.nitido_ai.chat_saved))
              : NitidoSnackbar.error(
                  SnackbarParams(t.nitido_ai.chat_save_failed),
                );
        }
      } else {
        content = jsonEncode({'error': 'user_rejected'});
      }

      messages.add(<String, dynamic>{
        'role': 'tool',
        'tool_call_id': pending.toolCallId,
        'name': pending.toolName,
        'content': content,
      });
    }

    if (!mounted) return;
    // Make sure there's a placeholder bubble for the post-approval reply so
    // the live token stream has a target to append into.
    if (_messages.isEmpty || _messages.last.role != 'assistant') {
      setState(() {
        _messages.add(const _ChatMessage(role: 'assistant', text: ''));
      });
    } else if (_messages.last.text.isNotEmpty) {
      setState(() {
        _messages.add(const _ChatMessage(role: 'assistant', text: ''));
      });
    }
    await _handleAgentResult(
      await _agent.resume(
        messages: messages,
        onTextChunk: _appendChunkToLastAssistant,
      ),
    );
  }

  void _replaceLastAssistant(String text, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
        _messages.removeLast();
      }
      _messages.add(
        _ChatMessage(role: 'assistant', text: text, isError: isError),
      );
    });
  }

  /// Fills the empty bubble that waits for the answer, or adds other one if
  /// some text has already arrived.
  void _addAssistant(String text, {bool isError = false}) {
    if (!mounted) return;
    if (_messages.isNotEmpty && _messages.last.text.trim().isEmpty) {
      return _replaceLastAssistant(text, isError: isError);
    }
    setState(() {
      _messages.add(
        _ChatMessage(role: 'assistant', text: text, isError: isError),
      );
    });
    _scrollToBottom();
  }

  /// Every end of a request without a useful answer. If the user has already
  /// approved something, what failed is the answer: an error would make them
  /// repeat it.
  void _showNoAnswer({String? code, String? message}) {
    if (!mounted) return;
    final t = Translations.of(context).nitido_ai;

    if (_hasFailedToSave) {
      _addAssistant(t.chat_save_failed, isError: true);
    } else if (_hasSaved) {
      _addAssistant(t.chat_saved);
    } else {
      _addAssistant(message ?? aiErrorMessage(t, code), isError: true);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Translations.of(context).nitido_ai;

    // Perf-fix #1: hoist every appStateSettings read out of the widget tree so
    // rebuilds do not re-hash the settings map repeatedly mid-frame. The
    // avatar id is read once per build and passed down as a plain String.
    final nexusAiEnabled = appStateSettings[SettingKey.nexusAiEnabled] == '1';
    final aiVoiceEnabled = appStateSettings[SettingKey.aiVoiceEnabled] != '0';
    final voiceAffordance = nexusAiEnabled && aiVoiceEnabled;
    final avatarId = appStateSettings[SettingKey.avatar] ?? 'man';

    if (!nexusAiEnabled || appStateSettings[SettingKey.aiChatEnabled] != '1') {
      return Scaffold(
        appBar: _buildAppBar(t),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              t.chat_disabled,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    final typingLabel = _isUsingTools ? 'Ejecutando…' : 'Pensando…';

    return Scaffold(
      appBar: _buildAppBar(t),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? ChatEmptyState(
                    onSuggestionTap: (p) => _sendToAgent(userText: p),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isUser = message.role == 'user';
                      final isThinking =
                          !isUser &&
                          message.kind == ChatMessageKind.text &&
                          message.text.isEmpty &&
                          _isSending;

                      if (message.kind == ChatMessageKind.card &&
                          message.card != null) {
                        final chips = _chipsFor(message.card!);
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: NitidoAiTokens.bubbleGap,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (message.text.isNotEmpty) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: AiBubble(
                                    child: RepaintBoundary(
                                      child: NitidoAiMarkdown(
                                        data: message.text,
                                        onUser: false,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: NitidoAiTokens.bubbleGap,
                                ),
                              ],
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _buildCard(message.card!),
                              ),
                              if (chips.isNotEmpty)
                                SuggestChips(
                                  suggestions: chips,
                                  onTap: _onChipTap,
                                  padding: const EdgeInsets.only(
                                    top: NitidoAiTokens.bubbleGap,
                                    left: 4,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: NitidoAiTokens.bubbleGap,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: isUser
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          children: [
                            Flexible(
                              child: isThinking
                                  ? Align(
                                      alignment: Alignment.centerLeft,
                                      child: TypingDots(label: typingLabel),
                                    )
                                  : isUser
                                  ? Align(
                                      alignment: Alignment.centerRight,
                                      child: UserBubble(text: message.text),
                                    )
                                  : Align(
                                      alignment: Alignment.centerLeft,
                                      child: AiBubble(
                                        child: RepaintBoundary(
                                          child: NitidoAiMarkdown(
                                            data: message.text,
                                            onUser: false,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                            if (isUser) ...[
                              const SizedBox(
                                width: NitidoAiTokens.bubbleGap / 1.5,
                              ),
                              UserAvatarDisplay(avatar: avatarId, size: 24),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
          ChatInputBar(
            controller: _controller,
            focusNode: _inputFocus,
            hint: _isUsingTools
                ? t.chat_input_hint_using_tools
                : t.chat_input_hint_default,
            isSending: _isSending,
            isUsingTools: _isUsingTools,
            voiceAffordance: voiceAffordance,
            onSend: () => _send(),
            onMicTap: voiceAffordance ? () => _onMicTap() : null,
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Translations$nitido_ai$en t) {
    return AppBar(
      title: Row(
        spacing: 10,
        children: [
          const NitidoAiOrb(size: 28, showGlow: false),
          Text(t.chat_header),
        ],
      ),
    );
  }
}

enum ChatMessageKind { text, card }

class _ChatMessage {
  final String role;
  final String text;
  final ChatMessageKind kind;
  final ChatCardPayload? card;

  /// It was written by the app, not by the model, which must not read it
  final bool isError;

  const _ChatMessage({
    required this.role,
    required this.text,
    this.kind = ChatMessageKind.text,
    this.card,
    this.isError = false,
  });
}

/// Bottom sheet asking the user to approve what the chat agent wants to save.
/// Returns `true` on approve, `false` on reject, `null` if the sheet was
/// dismissed (treated as reject upstream).
Future<bool?> showToolApprovalSheet(
  BuildContext context, {
  required TransactionDraft draft,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _ToolApprovalSheet(draft),
  );
}

class _ToolApprovalSheet extends StatelessWidget {
  const _ToolApprovalSheet(this.draft);

  final TransactionDraft draft;

  String _titleFor(Translations$nitido_ai$en t) =>
      switch (draft.transaction.type) {
        TransactionType.income => t.chat_tool_create_transaction_income,
        TransactionType.expense => t.chat_tool_create_transaction_expense,
        TransactionType.transfer => t.chat_tool_create_transfer,
      };

  IconData get _icon => switch (draft.transaction.type) {
    TransactionType.income => Icons.trending_up_rounded,
    TransactionType.expense => Icons.shopping_bag_rounded,
    TransactionType.transfer => Icons.swap_horiz_rounded,
  };

  /// Everything that will be saved
  List<_Summary> _summaryLines(Translations$nitido_ai$en t) {
    final transaction = draft.transaction;
    final receiving = draft.receivingAccount;

    return [
      if (draft.isConverted)
        _Summary(
          t.chat_tool_field_said_amount,
          '${NumberFormat.decimalPattern().format(draft.saidAmount)} '
          '${draft.saidCurrency}',
        ),
      _Summary(
        t.chat_tool_field_amount,
        _fmtAmount(transaction.value.abs(), draft.account.currency),
      ),
      if (receiving != null) ...[
        _Summary(t.chat_tool_field_from_account, draft.account.name),
        _Summary(t.chat_tool_field_to_account, receiving.name),
        _Summary(
          t.chat_tool_field_value_in_destiny,
          _fmtAmount(transaction.valueInDestiny!, receiving.currency),
        ),
      ] else ...[
        _Summary(t.chat_tool_field_account, draft.account.name),
        if (draft.category case final category?)
          _Summary(t.chat_tool_field_category, category.name),
      ],
      _Summary(
        t.chat_tool_field_date,
        DateFormat.yMMMd().add_Hm().format(transaction.date),
      ),
      if (transaction.status == TransactionStatus.pending)
        _Summary(t.chat_tool_field_status, t.chat_tool_pending),
      if (transaction.title case final title?)
        _Summary(t.chat_tool_field_description, title),
      if (transaction.notes case final notes?)
        _Summary(t.chat_tool_field_notes, notes),
    ];
  }

  // The code is there because many currencies use the symbol of the dollar
  static String _fmtAmount(double amount, CurrencyInDB currency) =>
      '${UINumberFormatter.currency(amountToConvert: amount, currency: currency).getFormattedAmount()}'
      ' (${currency.code})';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Translations.of(context).nitido_ai;
    final lines = _summaryLines(t);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: cs.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _titleFor(t),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              t.chat_tool_review_subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lines
                    .map(
                      (l) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 110,
                              child: Text(
                                l.label,
                                style: TextStyle(
                                  color: cs.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                l.value,
                                style: TextStyle(
                                  color: cs.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(t.chat_tool_cta_cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(t.chat_tool_cta_approve),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary {
  final String label;
  final String value;
  const _Summary(this.label, this.value);
}
