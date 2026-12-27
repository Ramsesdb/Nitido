import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

typedef DialogChoice<T> = ({String label, T value, bool isDangerous});

/// The wait of the answers that may delete data: they can appear where the last
/// button was, and a double tap would reach them.
const confirmationDelay = Duration(seconds: 1);

/// Asks something that has more than one answer. It returns `null` if the user
/// cancels it. The answers can not be tapped until [answersAfter] has passed,
/// with a timer and not an animation: the phone can make those instant.
Future<T?> showChoiceDialog<T>(
  BuildContext context, {
  required String title,
  required String message,
  required List<DialogChoice<T>> choices,
  String? cancelText,
  Duration answersAfter = Duration.zero,
}) => showDialog<T>(
  context: context,
  builder: (context) => AlertDialog(
    // With a large text, the title scrolls too instead of hiding the message,
    // and grows no more than the one of an app bar: what is chosen here may
    // delete the data, and what it does must be seen
    scrollable: true,
    title: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.34,
      child: Text(title),
    ),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(cancelText ?? Translations.of(context).ui_actions.cancel),
      ),
      for (final (:label, :value, :isDangerous) in choices)
        _EnabledAfter(
          delay: answersAfter,
          builder: (isEnabled) => FilledButton(
            style: isDangerous
                ? FilledButton.styleFrom(
                    backgroundColor: AppColors.of(context).danger,
                  )
                : null,
            onPressed: isEnabled
                ? () => Navigator.of(context).pop(value)
                : null,
            child: Text(label),
          ),
        ),
    ],
  ),
);

Future<bool> showDangerDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmText,
  Duration confirmAfter = Duration.zero,
}) async =>
    await showChoiceDialog(
      context,
      title: title,
      message: message,
      answersAfter: confirmAfter,
      choices: [
        (
          label: confirmText ?? Translations.of(context).ui_actions.confirm,
          value: true,
          isDangerous: true,
        ),
      ],
    ) ??
    false;

/// The second question before what is on this device is deleted: a single tap on
/// one of the answers of the first one is not enough.
Future<bool> confirmDiscardingData(BuildContext context) {
  final t = Translations.of(context).more.account;

  return showDangerDialog(
    context,
    title: t.discard_confirm_title,
    message: t.discard_confirm_message,
    confirmText: t.discard_confirm,
    confirmAfter: confirmationDelay,
  );
}

/// What [builder] makes can not be used until [delay] has passed.
class _EnabledAfter extends StatefulWidget {
  const _EnabledAfter({required this.delay, required this.builder});

  final Duration delay;
  final Widget Function(bool isEnabled) builder;

  @override
  State<_EnabledAfter> createState() => _EnabledAfterState();
}

class _EnabledAfterState extends State<_EnabledAfter> {
  late var _isEnabled = widget.delay == Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_isEnabled) return;

    _timer = Timer(widget.delay, () => setState(() => _isEnabled = true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_isEnabled);
}

/// Covers the screen while [action] is running.
Future<T> showProgress<T>(
  BuildContext context,
  Future<T> Function() action,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  unawaited(navigator.push(route));

  try {
    return await action();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

/// Signs in, asking what to do with the data of this device when it is not
/// clear.
Future<SignInResult> signInWithDialogs(BuildContext context) {
  final t = Translations.of(context).more.account;
  final notice = AutoBackupService.instance.deletionNotice;

  return SessionService.instance.signIn(
    confirmReplacing: () async =>
        context.mounted &&
        await showDangerDialog(
          context,
          title: t.other_owner_title,
          message: [t.other_owner_message, ?notice].join('\n\n'),
          confirmText: t.other_owner_confirm,
        ),
    chooseData: ({required isCloudEmpty}) async {
      if (!context.mounted) return null;

      final choice = await showChoiceDialog(
        context,
        title: isCloudEmpty ? t.unowned_title : t.both_title,
        message: [
          isCloudEmpty
              ? t.unowned_message(
                  email: SessionService.instance.sync.currentUserEmail ?? '',
                )
              : t.both_message,
          ?notice,
        ].join('\n\n'),
        choices: [
          (
            label: isCloudEmpty ? t.unowned_discard : t.both_cloud,
            value: LocalDataChoice.discard,
            isDangerous: true,
          ),
          (
            label: isCloudEmpty ? t.unowned_keep : t.both_merge,
            value: LocalDataChoice.keep,
            isDangerous: false,
          ),
        ],
      );
      if (choice != LocalDataChoice.discard) return choice;

      return context.mounted && await confirmDiscardingData(context)
          ? choice
          : null;
    },
  );
}
