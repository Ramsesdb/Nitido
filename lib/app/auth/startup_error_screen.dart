import 'package:flutter/material.dart';
import 'package:nitido/core/database/backup/database_rescue.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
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
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.light(),
    darkTheme: ThemeData.dark(),
    home: StartupErrorScreen(onRetry: onRetry),
  );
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

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 64),
                const SizedBox(height: 24),
                Text(
                  t.startup_error.title,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  t.startup_error.description,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _isBusy ? null : () => _run(widget.onRetry),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(t.ui_actions.retry),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isBusy ? null : () => _run(_export),
                  icon: const Icon(Icons.save_alt_rounded),
                  label: Text(t.startup_error.export),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
