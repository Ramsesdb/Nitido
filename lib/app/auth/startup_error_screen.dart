import 'package:flutter/material.dart';
import 'package:nitido/app/auth/auth_widgets.dart';
import 'package:nitido/core/database/backup/database_rescue.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
import 'package:nitido/core/database/services/user-setting/enum/app-fonts.enum.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/fit_words.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:share_plus/share_plus.dart';

/// Shown instead of the app when it can not be started, usually because the
/// database can not be opened. It can not use the database nor the settings.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  /// Starts the app again, replacing this one or showing it another time.
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    // The theme of a new installation, as the settings can not be trusted
    ThemeData theme({required bool isDark}) => getThemeData(
      context,
      isDark: isDark,
      amoledMode: true,
      lightDynamic: null,
      darkDynamic: null,
      accentColor: 'auto',
      fontFamily: AppFonts.nunito.fontFamilyName,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme(isDark: false),
      darkTheme: theme(isDark: true),
      home: StartupErrorScreen(onRetry: onRetry),
    );
  }
}

class StartupErrorScreen extends StatefulWidget {
  const StartupErrorScreen({super.key, required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  State<StartupErrorScreen> createState() => _StartupErrorScreenState();
}

class _StartupErrorScreenState extends State<StartupErrorScreen> {
  bool _isBusy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _isBusy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _export() async {
    // The lock of the app could be enabled, but there is no way to know it here
    final auth = await AppLockService.instance.authenticate(
      t.settings.security.biometric.reason,
    );
    if (auth == DeviceAuthResult.failed) return;

    try {
      final files = await rescueDatabase();
      if (files.isEmpty) throw StateError('There is no database');

      await SharePlus.instance.share(
        ShareParams(files: [for (final file in files) XFile(file.path)]),
      );
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'The database was not exported');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.startup_error.export_failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScaffold(
      body: AuthLayout(
        // The buttons stay in the middle, away from the notice of a failed
        // export
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: cardSurfaceDecoration(context),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 56,
                      color: AppColors.of(context).danger,
                    ),
                    const SizedBox(height: 16),
                    FitWords(
                      minScale: 0.5,
                      child: Text(
                        t.startup_error.title,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      t.startup_error.description,
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isBusy ? null : () => _run(widget.onRetry),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(t.ui_actions.retry),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isBusy ? null : () => _run(_export),
              icon: const Icon(Icons.save_alt_rounded),
              label: Text(t.startup_error.export, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
