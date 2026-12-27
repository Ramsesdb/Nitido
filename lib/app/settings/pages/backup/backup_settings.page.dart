import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/pages/backup/auto_backup.page.dart';
import 'package:nitido/app/settings/pages/backup/cloud_section.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/app/settings/pages/backup/import_csv.page.dart';
import 'package:nitido/app/settings/pages/backup/restore_backup.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/routes/destinations.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import 'package:nitido/core/database/services/category/category_service.dart';
import '../../widgets/settings_section.dart';

class BackupSettingsPage extends StatefulWidget {
  const BackupSettingsPage({super.key});

  @override
  State<BackupSettingsPage> createState() => _BackupSettingsPageState();
}

class _BackupSettingsPageState extends State<BackupSettingsPage> {
  var _previousDatabase = BackupDatabaseService().getPreviousDatabase();
  var _failedDatabase = BackupDatabaseService().getFailedRestoreDatabase();

  /// Runs an [action] that replaces the data, and returns whether it did.
  Future<void> _restore(Future<bool> Function(BuildContext) action) async {
    final isReplaced = await action(context);
    if (isReplaced && mounted) await askAboutCloudAfterRestoring(context);
    // Nothing was collected from the mailbox of Claude meanwhile. Now it goes
    // to the data that the user keeps
    unawaited(AiMailbox.instance.collect());
    if (!isReplaced) {
      // A restore that failed may have left a copy to undo it
      if (mounted) {
        setState(() {
          _previousDatabase = BackupDatabaseService().getPreviousDatabase();
          _failedDatabase = BackupDatabaseService().getFailedRestoreDatabase();
        });
      }
      return;
    }

    RouteUtils.popAllRoutesExceptFirst();
    tabsPageKey.currentState?.changePage(AppMenuDestinationsID.dashboard);
  }

  /// Offers to go back to the data of [database], if there is any.
  Widget _copyTile(
    Future<File?> database, {
    required String title,
    required String description,
    required Future<bool> Function(BuildContext) action,
  }) => FutureBuilder(
    future: database,
    builder: (context, snapshot) {
      final file = snapshot.data;
      if (file == null) return const SizedBox.shrink();

      return ListTile(
        title: Text(title),
        subtitle: Text(
          '$description '
          '(${DateFormat.yMMMd().add_Hm().format(file.lastModifiedSync())})',
        ),
        onTap: () => _restore(action),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.more.data.display,
      body: SettingsPageBody(
        children: [
          SettingsSection(
            title: t.backup.import.title,
            children: [
              ListTile(
                title: Text(t.backup.import.restore_backup),
                subtitle: Text(t.backup.import.restore_backup_descr),
                onTap: () => _restore(restoreBackup),
              ),
              _copyTile(
                _previousDatabase,
                title: t.backup.import.undo_restore,
                description: t.backup.import.undo_restore_descr,
                action: undoLastRestore,
              ),
              _copyTile(
                _failedDatabase,
                title: t.backup.import.recover_failed_restore,
                description: t.backup.import.recover_failed_restore_descr,
                action: recoverFailedRestore,
              ),
              ListTile(
                title: Text(t.backup.import.manual_import.title),
                subtitle: Text(t.backup.import.manual_import.descr),
                onTap: () {
                  RouteUtils.pushRoute(const ImportCSVPage());
                },
              ),
            ],
          ),
          SettingsSection(
            title: t.backup.export.title_short,
            children: [
              ListTile(
                title: Text(t.backup.export.title),
                subtitle: Text(t.backup.export.description),
                onTap: () {
                  RouteUtils.pushRoute(const ExportDataPage());
                },
              ),
              ListTile(
                title: Text(t.backup.auto.title),
                subtitle: Text(
                  AutoBackupService.instance.isEnabled
                      ? t.backup.auto.enabled
                      : t.backup.auto.disabled,
                ),
                onTap: () async {
                  await RouteUtils.pushRoute(const AutoBackupPage());
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
          SettingsSection(
            title: t.backup.about.title,
            children: [
              ListTile(
                leading: const Icon(Icons.schedule_rounded),
                title: Text(t.backup.about.modify_date),
                subtitle: FutureBuilder(
                  future: AppDB.instance.databasePath,
                  builder: (context, snapshot) {
                    final path = snapshot.data;

                    if (path == null || path.isEmpty) {
                      return const Text('----');
                    }

                    return Text(
                      DateFormat.yMMMd().add_Hm().format(
                        File(path).lastModifiedSync(),
                      ),
                    );
                  },
                ),
              ),
              ListTile(
                leading: const Icon(Icons.sd_storage_outlined),
                title: Text(t.backup.about.size),
                subtitle: FutureBuilder(
                  future: AppDB.instance.databasePath.then(
                    (value) => File(value).stat(),
                  ),
                  builder: (context, snapshot) {
                    final fileStats = snapshot.data;

                    if (fileStats == null) {
                      return const Text('----');
                    }

                    return Text(fileStats.size.readableFileSize());
                  },
                ),
              ),
              ListTile(
                title: const Text('Limpieza de adjuntos huerfanos'),
                subtitle: const Text(
                  'Eliminar archivos o registros de adjuntos inconsistentes',
                ),
                leading: const Icon(Icons.cleaning_services_outlined),
                onTap: () async {
                  final confirmed = await confirmDialog(
                    context,
                    icon: Icons.warning_rounded,
                    dialogTitle: t.backup.repair.orphans.title,
                    contentParagraphs: [Text(t.backup.repair.orphans.descr)],
                    showCancelButton: true,
                    confirmationText: t.ui_actions.delete,
                  );
                  if (confirmed != true) return;

                  final removed = await AttachmentsService.instance
                      .purgeOrphans();

                  if (!context.mounted) return;
                  NitidoSnackbar.success(
                    SnackbarParams('Limpieza completada: $removed elementos'),
                  );
                },
              ),

              ListTile(
                title: const Text('Reparar Datos'),
                subtitle: const Text('Reinicializar categorías por defecto'),
                leading: const Icon(Icons.build_rounded, color: Colors.orange),
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('¿Reparar datos?'),
                      content: const Text(
                        'Esto intentará crear las categorías predeterminadas nuevamente. No borrará tus datos actuales.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Reparar'),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    try {
                      final restored = await CategoryService.instance
                          .restoreMissingDefaultCategories();

                      if (context.mounted) {
                        NitidoSnackbar.success(
                          SnackbarParams(
                            restored == 0
                                ? t.backup.repair.nothing_missing
                                : t.backup.repair.restored(x: restored),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        NitidoSnackbar.error(SnackbarParams('Error: $e'));
                      }
                    }
                  }
                },
              ),
            ],
          ),
          SettingsSection(
            title: t.backup.sync.title,
            children: const [CloudSection()],
          ),
        ],
      ),
    );
  }
}
