import 'package:flutter/material.dart';
import 'package:nitido/app/settings/pages/ai/claude_mailbox.page.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_paste_result.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_client.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Why the mailbox of Claude did not work.
String mailboxProblemText(Translations t, MailboxProblem problem) {
  final errors = t.ai_mailbox.errors;

  return switch (problem) {
    MailboxProblem.badAddress => errors.bad_address,
    MailboxProblem.unreachable => errors.unreachable,
    MailboxProblem.serverError => errors.server,
    MailboxProblem.wrongAppKey => errors.wrong_app_key,
    MailboxProblem.wrongAiKey => errors.wrong_ai_key,
    MailboxProblem.sameKeys => errors.same_keys,
    MailboxProblem.dailyLimit => errors.daily_limit,
    MailboxProblem.unexpected => errors.unexpected,
    MailboxProblem.failed => errors.failed,
  };
}

/// What the user has to know about the mailbox of Claude: the proposals that
/// could not be added or that expired and, in the inbox, why it does not work.
/// Nothing is shown if there is nothing to tell.
class MailboxNotices extends StatelessWidget {
  const MailboxNotices({super.key, this.isInInbox = false});

  final bool isInInbox;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final t = Translations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void tell(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    try {
      await action();
    } on MailboxException catch (e) {
      tell(mailboxProblemText(t, e.problem));
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Mailbox notices');
      tell(t.ai_mailbox.errors.failed);
    }
  }

  /// The inbox is below: a notice can not take all the screen.
  Widget _line(String text) => Text(
    text,
    maxLines: isInInbox ? 2 : null,
    overflow: isInInbox ? TextOverflow.ellipsis : null,
  );

  Widget _notice(
    BuildContext context, {
    required List<Widget> lines,
    required String action,
    required VoidCallback onPressed,
  }) => Card(
    margin: const EdgeInsets.fromLTRB(0, 8, 0, 0),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...lines,
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onPressed, child: Text(action)),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final mailbox = AiMailbox.instance;
    final translations = Translations.of(context);
    final t = translations.ai_mailbox;

    return ValueListenableBuilder(
      valueListenable: mailbox.state,
      builder: (context, state, _) {
        final problem = state.problem;
        final notices = [
          // Offline or out of the daily limit, it works again by itself
          if (isInInbox &&
              problem != null &&
              problem != MailboxProblem.unreachable &&
              problem != MailboxProblem.dailyLimit)
            _notice(
              context,
              lines: [
                _line(
                  t.collect_failed(
                    reason: mailboxProblemText(translations, problem),
                  ),
                ),
              ],
              action: t.review,
              onPressed: () => RouteUtils.pushRoute(const ClaudeMailboxPage()),
            ),
          if (state.rejected.isNotEmpty)
            _notice(
              context,
              lines: [
                _line(t.rejected(n: state.rejected.length)),
                // They have amounts
                for (final rejected
                    in isInInbox ? state.rejected.take(3) : state.rejected)
                  BlurBasedOnPrivateMode(
                    child: _line(aiRejectedLine(translations, rejected.row)),
                  ),
                if (isInInbox && state.rejected.length > 3) _line('…'),
              ],
              action: t.discard_rejected,
              onPressed: () =>
                  _run(context, () => mailbox.discard(state.rejected)),
            ),
          if (state.newExpired > 0)
            _notice(
              context,
              lines: [_line(t.expired(n: state.newExpired))],
              action: t.understood,
              onPressed: () => _run(context, mailbox.dismissExpired),
            ),
        ];

        return Padding(
          padding: isInInbox && notices.isNotEmpty
              ? const EdgeInsets.symmetric(horizontal: 16)
              : EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: notices,
          ),
        );
      },
    );
  }
}
