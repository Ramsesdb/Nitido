import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/auth/session_dialogs.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/app/auth/welcome_screen.dart';
import 'package:nitido/app/settings/pages/backup/restore_backup.dart';
import 'package:nitido/app/settings/pages/backup/sync_result_message.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The state of the copy of the data in the cloud, and what can be done with
/// it.
class CloudSection extends StatefulWidget {
  const CloudSection({super.key});

  @override
  State<CloudSection> createState() => _CloudSectionState();
}

class _CloudSectionState extends State<CloudSection> {
  final _sync = SessionService.instance.sync;
  late final _state = _sync.watchState();

  Future<void> _run({
    required String title,
    required String message,
    required Future<SyncResult> Function() action,
  }) async {
    // What to do with a restored backup is chosen first
    if (await _sync.isWaitingForChoice()) {
      if (mounted) await askAboutCloudAfterRestoring(context);
      return;
    }
    if (!mounted) return;

    final confirmed = await showChoiceDialog(
      context,
      title: title,
      message: message,
      choices: [
        (
          label: Translations.of(context).ui_actions.continue_text,
          value: true,
          isDangerous: false,
        ),
      ],
    );
    if (confirmed != true || !mounted) return;

    final result = await showProgress(context, action);
    if (mounted) await _showResult(result);
  }

  Future<void> _turnOn() async {
    final result = await showProgress(context, () async {
      await _sync.setSyncEnabled(true);
      return _sync.syncNow();
    });
    if (mounted) await _showResult(result);
  }

  Future<void> _showResult(SyncResult result) async {
    switch (result.status) {
      case SyncStatus.restoredBackup || SyncStatus.notOwner:
        await askAboutCloudAfterRestoring(context);
      default:
        showSyncResult(Translations.of(context), result);
    }
  }

  String _describe(Translations translations, SyncState state) {
    final t = translations.backup.sync;
    if (state.isRunning) return t.running;

    final last = state.lastSuccess;

    return [
      last == null
          ? t.never
          : t.last(date: DateFormat.yMMMd().add_Hm().format(last)),
      if (state.pending > 0) t.pending(n: state.pending),
      if (state.lastResult case final result? when !result.isComplete)
        syncResultMessage(translations, result),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final translations = Translations.of(context);
    final t = translations.backup.sync;

    if (_sync.currentUserId == null) {
      return ListTile(
        leading: const Icon(Icons.login_rounded),
        title: Text(t.sign_in),
        subtitle: Text(t.sign_in_descr),
        onTap: () async {
          await RouteUtils.pushRoute(const WelcomeScreen());
          if (mounted) setState(() {});
        },
      );
    }

    return StreamBuilder(
      stream: _state,
      builder: (context, snapshot) {
        final state = snapshot.data ?? const SyncState();

        return Column(
          children: [
            ListTile(
              leading: state.isRunning
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_sync_outlined),
              title: Text(_sync.currentUserEmail ?? t.title),
              subtitle: Text(_describe(translations, state)),
            ),
            if (state.lastResult?.status == SyncStatus.disabled)
              ListTile(
                leading: const Icon(Icons.sync_rounded),
                title: Text(t.turn_on),
                subtitle: Text(t.turn_on_descr),
                onTap: _turnOn,
              )
            else ...[
              ListTile(
                leading: const Icon(Icons.cloud_upload_outlined),
                title: Text(t.upload),
                subtitle: Text(t.upload_descr),
                enabled: !state.isRunning,
                onTap: () => _run(
                  title: t.upload,
                  message: t.upload_confirm,
                  action: _sync.uploadEverything,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cloud_download_outlined),
                title: Text(t.download),
                subtitle: Text(t.download_descr),
                enabled: !state.isRunning,
                onTap: () => _run(
                  title: t.download,
                  message: t.download_confirm,
                  action: _sync.downloadEverything,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
