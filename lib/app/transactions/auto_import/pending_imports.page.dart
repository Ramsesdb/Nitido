import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_paste_result.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_share.page.dart';
import 'package:nitido/app/transactions/auto_import/proposal_review.page.dart';
import 'package:nitido/app/transactions/auto_import/widgets/batch_summary_dialog.dart';
import 'package:nitido/app/transactions/auto_import/widgets/mailbox_notices.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/app/settings/pages/auto_import/auto_import_settings.page.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Page showing the inbox of auto-imported transaction proposals.
///
/// Two tabs:
/// - "Por revisar": pending proposals awaiting user action, with the possible
///   duplicates at the end.
/// - "Historial": confirmed + rejected proposals.
class PendingImportsPage extends StatefulWidget {
  const PendingImportsPage({super.key});

  @override
  State<PendingImportsPage> createState() => _PendingImportsPageState();
}

const _toReview = [
  TransactionProposalStatus.pending,
  TransactionProposalStatus.duplicate,
];

class _PendingImportsPageState extends State<PendingImportsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  /// The proposals that the user is selecting, or null when not selecting.
  Set<String>? _selected;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  /// Asks Binance and the mailbox of Claude, if they are on.
  Future<void> _onRefresh() async {
    final fromClaude = AiMailbox.instance.collect(isAsked: true);
    final (:isActive, :added, :error) = await CaptureOrchestrator.instance
        .pollNow();
    final claude = await fromClaude;
    if (!mounted) return;

    if (claude != null && claude.added.isNotEmpty) {
      // Without the spinner of the list behind the dialog
      unawaited(
        _run(
          () => _offerToConfirm(
            claude.added,
            title: t.ai_mailbox.result_title,
            intro: Text(t.ai_mailbox.proposed(n: claude.added.length)),
          ),
        ),
      );
      return;
    }

    _showMessage(
      !isActive && claude == null
          ? 'Binance no esta activado. Las notificaciones y SMS llegan solos.'
          : added > 0
          ? 'Movimientos nuevos por revisar: $added'
          : claude?.problem != null
          ? t.ai_mailbox.collect_failed(
              reason: mailboxProblemText(t, claude!.problem!),
            )
          : error != null
          ? 'No se pudo consultar Binance. Intenta mas tarde.'
          : 'No hay movimientos nuevos',
    );
  }

  void _startSelecting([String? id]) {
    _tabController.index = 0;
    setState(() => _selected = {?id});
  }

  void _stopSelecting() {
    if (mounted) setState(() => _selected = null);
  }

  void _toggle(String id) => setState(() {
    final selected = _selected!;
    if (!selected.remove(id)) selected.add(id);
  });

  Future<void> _selectAll() async {
    final items = await PendingImportService.instance.getPendingImports().first;
    if (!mounted || _selected == null) return;

    setState(
      () => _selected = {
        for (final item in items)
          if (_toReview.any((s) => s.dbValue == item.status)) item.id,
      },
    );
  }

  /// Runs one thing at a time: a second tap does nothing until it ends.
  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Auto-import: several at once');
      _showMessage(t.pending_imports.failed);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showUndo(String message, Future<void> Function() undo) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 10),
          persist: false,
          action: SnackBarAction(
            label: t.ui_actions.undo,
            // Not through [_run]: it can not be ignored
            onPressed: () async {
              try {
                await undo();
                _showMessage(t.pending_imports.undone);
              } catch (e, stack) {
                Logger.recordError(e, stack, reason: 'Auto-import: undo');
                _showMessage(t.pending_imports.failed);
              }
            },
          ),
        ),
      );
  }

  Future<void> _confirmSelected() => _run(() async {
    final plan = await BatchReview.instance.plan(_selected ?? const {});
    if (!mounted) return;

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => BatchSummaryDialog(plan: plan),
    );
    if (isConfirmed == true) await _confirm(plan.ready);
  });

  /// What the AI brought waits in the inbox, and what needs no decision can be
  /// confirmed at once.
  Future<void> _offerToConfirm(
    Iterable<String> ids, {
    required String title,
    required Widget intro,
  }) async {
    final plan = await BatchReview.instance.plan(ids);
    if (!mounted) return;

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => BatchSummaryDialog(
        plan: plan,
        title: title,
        intro: intro,
        cancelLabel: t.ai_paste.review_later,
      ),
    );
    if (isConfirmed == true) await _confirm(plan.ready);
  }

  Future<void> _confirm(List<PlannedImport> ready) async {
    final saved = await BatchReview.instance.confirm(ready);
    _stopSelecting();
    _showUndo(
      t.pending_imports.saved(n: saved.length),
      () => BatchReview.instance.undoConfirm(saved),
    );
  }

  /// The clipboard is only read now, because the user asked.
  Future<void> _pasteFromAi() => _run(() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);

    final AiPasteResult result;
    try {
      result = await AiPasteImport.instance.import(clipboard?.text ?? '');
    } on AiBlockException catch (e) {
      if (mounted) await showAiPasteError(context, e.error);
      return;
    }
    if (!mounted) return;
    await _offerToConfirm(
      result.added,
      title: t.ai_paste.result_title,
      intro: AiPasteIntro(result: result),
    );
  });

  Future<void> _discard(Iterable<String> ids) =>
      _run(() => _askAndDiscard(ids));

  Future<void> _askAndDiscard(Iterable<String> ids, {String? detail}) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.pending_imports.discard_title(n: ids.length)),
        content: Text([?detail, t.pending_imports.discard_body].join(' ')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.ui_actions.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.ui_actions.discard),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;

    final discarded = await BatchReview.instance.discard(ids);
    _stopSelecting();
    _showUndo(
      t.pending_imports.discarded(n: discarded.length),
      () => BatchReview.instance.undoDiscard(discarded),
    );
  }

  Future<void> _discardBefore() => _run(() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      helpText: t.pending_imports.discard_before,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (date == null) return;

    final ids = await BatchReview.instance.toReviewBefore(date);
    if (!mounted) return;
    if (ids.isEmpty) return _showMessage(t.pending_imports.nothing_before);

    await _askAndDiscard(
      ids,
      detail: t.pending_imports.discard_before_body(
        date: MaterialLocalizations.of(context).formatShortDate(date),
      ),
    );
  });

  Future<void> _adjustBinanceBalance() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajustar al saldo de Binance'),
        content: const Text(
          'El saldo inicial de tu cuenta Binance cambiara para que su saldo '
          'actual sea el mismo que en Binance. Tus movimientos no cambian.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ajustar'),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;

    _showMessage(
      await CaptureOrchestrator.instance.adjustBinanceBalance()
          ? 'Saldo de Binance ajustado'
          : 'No se pudo ajustar. Revisa la conexion y que tengas una cuenta '
                'llamada Binance en USD.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return PopScope(
      // Going back leaves the selection first
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stopSelecting();
      },
      // One scaffold for both modes, so the list keeps its scroll position
      child: Scaffold(
        appBar: selected == null
            ? _buildAppBar()
            : _buildSelectionAppBar(selected),
        body: TabBarView(
          controller: _tabController,
          // Only what is left to review can be selected
          physics: selected == null
              ? null
              : const NeverScrollableScrollPhysics(),
          children: [
            Column(
              children: [
                if (selected == null) _buildAiButtons(),
                Expanded(
                  child: _PendingList(
                    statusFilter: _toReview,
                    // They scroll with the list: together they can be taller
                    // than the screen
                    header: selected == null
                        ? const MailboxNotices(isInInbox: true)
                        : null,
                    emptyMessage:
                        'No hay movimientos por revisar.\n'
                        'Las capturas apareceran aqui.',
                    onRefresh: _onRefresh,
                    selected: selected,
                    onToggle: _toggle,
                    onLongPress: _startSelecting,
                  ),
                ),
              ],
            ),
            _PendingList(
              statusFilter: const [
                TransactionProposalStatus.confirmed,
                TransactionProposalStatus.rejected,
              ],
              emptyMessage: 'No hay historial de propuestas.',
              onRefresh: _onRefresh,
            ),
          ],
        ),
        bottomNavigationBar: selected == null
            ? null
            : _buildSelectionBar(selected),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('Bandeja de auto-import'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Forzar sincronizacion',
          onPressed: _onRefresh,
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Configuracion auto-import',
          onPressed: () {
            RouteUtils.pushRoute(const AutoImportSettingsPage());
          },
        ),
        PopupMenuButton<void>(
          itemBuilder: (_) => [
            PopupMenuItem(
              onTap: _startSelecting,
              child: Text(t.pending_imports.select_many),
            ),
            PopupMenuItem(
              onTap: _discardBefore,
              child: Text(t.pending_imports.discard_before),
            ),
            PopupMenuItem(
              onTap: _adjustBinanceBalance,
              child: const Text('Ajustar al saldo de Binance'),
            ),
            PopupMenuItem(
              onTap: () =>
                  RouteUtils.pushRoute(const AiSharePage(isSummary: true)),
              child: Text(t.ai_paste.summary),
            ),
          ],
        ),
      ],
      bottom: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'Por revisar'),
          Tab(text: 'Historial'),
        ],
      ),
    );
  }

  Widget _buildAiButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _isBusy ? null : _pasteFromAi,
            icon: const Icon(Icons.content_paste),
            label: Text(t.ai_paste.paste),
          ),
          TextButton.icon(
            onPressed: () => RouteUtils.pushRoute(const AiSharePage()),
            icon: const Icon(Icons.auto_awesome),
            label: Text(t.ai_paste.instructions),
          ),
        ],
      ),
    );
  }

  AppBar _buildSelectionAppBar(Set<String> selected) {
    return AppBar(
      leading: CloseButton(onPressed: _stopSelecting),
      title: Text(t.pending_imports.selected(n: selected.length)),
      actions: [
        IconButton(
          icon: const Icon(Icons.select_all),
          tooltip: t.ui_actions.select_all,
          onPressed: _selectAll,
        ),
      ],
    );
  }

  Widget _buildSelectionBar(Set<String> selected) {
    final canAct = selected.isNotEmpty && !_isBusy;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canAct ? () => _discard({...selected}) : null,
                icon: const Icon(Icons.block),
                label: Text(t.ui_actions.discard),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: canAct ? _confirmSelected : null,
                icon: const Icon(Icons.done_all),
                label: Text(t.ui_actions.confirm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingList extends StatelessWidget {
  const _PendingList({
    required this.statusFilter,
    required this.emptyMessage,
    required this.onRefresh,
    this.header,
    this.selected,
    this.onToggle,
    this.onLongPress,
  });

  final List<TransactionProposalStatus> statusFilter;
  final String emptyMessage;
  final Future<void> Function() onRefresh;

  /// Shown first, above the proposals.
  final Widget? header;

  /// The selected ones, or null when the user is not selecting.
  final Set<String>? selected;
  final void Function(String id)? onToggle;

  /// Starts selecting with the pressed one.
  final void Function(String id)? onLongPress;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PendingImportInDB>>(
      stream: PendingImportService.instance.getPendingImports(),
      builder: (context, snapshot) {
        // Each rebuild subscribes again: what was there stays meanwhile
        if (!snapshot.hasData &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allItems = snapshot.data ?? [];
        final items = [
          for (final status in statusFilter)
            ...allItems.where((item) => item.status == status.dbValue),
        ];
        if (!statusFilter.contains(TransactionProposalStatus.duplicate)) {
          items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        }
        final firstDuplicate = items.indexWhere(
          (item) => item.status == TransactionProposalStatus.duplicate.dbValue,
        );

        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              children: [
                ?header,
                const SizedBox(height: 120),
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }

        final headers = [?header];

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: headers.length + items.length,
            itemBuilder: (context, position) {
              if (position < headers.length) return headers[position];
              final index = position - headers.length;
              final item = items[index];
              final tile = _buildDismissibleTile(context, item);
              if (index != firstDuplicate) return tile;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Posibles duplicados',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  tile,
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDismissibleTile(BuildContext context, PendingImportInDB item) {
    final isPending =
        item.status == TransactionProposalStatus.pending.dbValue ||
        item.status == TransactionProposalStatus.duplicate.dbValue;

    if (selected case final selected?) {
      return PendingImportTile(
        pendingImport: item,
        isSelected: selected.contains(item.id),
        onTap: () => onToggle!(item.id),
      );
    }

    if (!isPending) {
      return PendingImportTile(
        pendingImport: item,
        onTap: () => _openReview(context, item),
      );
    }

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Swipe right -> reject
          await PendingImportService.instance.updatePendingImportStatus(
            item.id,
            TransactionProposalStatus.rejected,
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Propuesta rechazada'),
                action: SnackBarAction(
                  label: 'Deshacer',
                  onPressed: () {
                    PendingImportService.instance.updatePendingImportStatus(
                      item.id,
                      TransactionProposalStatus.fromDbValue(item.status),
                    );
                  },
                ),
              ),
            );
          }
          return true;
        } else {
          // Swipe left -> open review
          _openReview(context, item);
          return false;
        }
      },
      background: Container(
        color: Colors.red.shade400,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Icon(Icons.block, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.blue.shade400,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.rate_review_outlined, color: Colors.white),
      ),
      child: PendingImportTile(
        pendingImport: item,
        onTap: () => _openReview(context, item),
        onLongPress: onLongPress == null ? null : () => onLongPress!(item.id),
      ),
    );
  }

  void _openReview(BuildContext context, PendingImportInDB item) {
    RouteUtils.pushRoute(ProposalReviewPage(pendingImport: item));
  }
}
