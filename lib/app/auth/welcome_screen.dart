import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/app/auth/auth_widgets.dart';
import 'package:nitido/app/auth/returning_user_flow.dart';
import 'package:nitido/app/auth/session_dialogs.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/app/layout/page_switcher.dart';
import 'package:nitido/app/onboarding/onboarding.dart';
import 'package:nitido/app/settings/pages/backup/restore_backup.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/nitido_animated_logo.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Welcome screen, for the first run and to sign in later. Offers two paths:
/// 1. "Iniciar con Google" (primary) — see [SessionService.signIn].
/// 2. "Continuar sin cuenta" (secondary) — fully local, no auth required.
///
/// Both paths set `AppDataKey.onboarded = '1'` at the end. Who does not have any
/// data goes to the 10-slide [OnboardingPage], that is the one that flips
/// `AppDataKey.introSeen`. A backup can also be restored from here.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await action();
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });
  }

  // No pre-seed: the slide 9 of the onboarding runs `PersonalVESeeder.seedAll`
  // with the banks that the user picks in the slide 4. If there were already
  // accounts, it would not add any of them.

  /// Returns the error, if there is any.
  Future<String?> _continueWithoutAccount() async {
    final t = Translations.of(context).more;

    try {
      final isClean = await SessionService.instance.continueWithoutAccount();
      if (!isClean && mounted) {
        await confirmDialog(
          context,
          dialogTitle: t.data.delete_all_incomplete_title,
          contentParagraphs: [Text(t.data.delete_all_incomplete)],
        );
      }
      if (mounted) _enter(orElse: const OnboardingPage());
      return null;
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not continue without account');
      return t.account.continue_failed;
    }
  }

  Future<String?> _signInWithGoogle() async {
    final t = Translations.of(context).more;
    final result = await signInWithDialogs(context);
    if (!mounted) return null;

    switch (result) {
      case SignInResult.newUser:
        _enter(orElse: const OnboardingPage());
      case SignInResult.restoredBackup:
        await askAboutCloudAfterRestoring(context);
        if (mounted) _welcomeBack();
      case SignInResult.returningUser:
        _welcomeBack();
      case SignInResult.cancelled:
        break;
      case SignInResult.offline:
        return t.account.sign_in_offline;
      case SignInResult.failed:
        return t.account.sign_in_failed;
      case SignInResult.notDeleted:
        return t.data.delete_all_incomplete;
    }

    return null;
  }

  Future<String?> _restoreBackup() async {
    try {
      if (!await restoreBackup(context)) return null;
      await AppDataService.instance.setItem(AppDataKey.introSeen, '1');
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not open the restored backup');
    }

    return mounted ? _continueWithoutAccount() : null;
  }

  void _welcomeBack() {
    final SessionService(:isFirstTime, :userName) = SessionService.instance;
    final welcome = ReturningUserFlow(displayName: userName);

    isFirstTime ? _goTo(welcome) : _enter(orElse: welcome);
  }

  /// Opens the app if the user has already seen the intro, or [orElse].
  void _enter({required Widget orElse}) {
    final navigator = Navigator.of(context);

    if (appStateData[AppDataKey.introSeen] != '1') {
      _goTo(orElse);
    } else if (navigator.canPop()) {
      // This screen was opened from the settings
      navigator.popUntil((route) => route.isFirst);
    } else {
      _goTo(PageSwitcher(key: tabsPageKey));
    }
  }

  void _goTo(Widget page) => unawaited(
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => page),
      (route) => false,
    ),
  );

  @override
  Widget build(BuildContext context) => AuthScaffold(
    body: AuthLayout(
      content: const NitidoAnimatedLogo(
        showIcon: true,
        subtitle: 'Tus cuentas, por fin claras.',
        iconSize: 110,
        fontSize: 44,
        animateIn: true,
      ),
      actions: [
        if (_errorMessage case final message?) AuthErrorBanner(message),
        AuthPrimaryButton(
          label: 'Iniciar con Google',
          icon: Icons.arrow_forward,
          loading: _isLoading,
          onPressed: () => _run(_signInWithGoogle),
        ),
        OutlinedButton(
          onPressed: _isLoading ? null : () => _run(_continueWithoutAccount),
          child: const Text(
            'Continuar sin cuenta',
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          onPressed: _isLoading ? null : () => _run(_restoreBackup),
          child: Text(
            Translations.of(context).backup.import.restore_backup,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}
