import 'package:flutter/material.dart';
import 'package:nitido/app/transactions/auto_import/proposal_review.page.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/app/settings/pages/auto_import/auto_import_settings.page.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';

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

class _PendingImportsPageState extends State<PendingImportsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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

  Future<void> _onRefresh() async {
    final (:isActive, :added, :error) = await CaptureOrchestrator.instance
        .pollNow();

    _showMessage(
      !isActive
          ? 'Binance no esta activado. Las notificaciones y SMS llegan solos.'
          : added > 0
          ? 'Movimientos nuevos por revisar: $added'
          : error != null
          ? 'No se pudo consultar Binance. Intenta mas tarde.'
          : 'No hay movimientos nuevos',
    );
  }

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
    return Scaffold(
      appBar: AppBar(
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
                onTap: _adjustBinanceBalance,
                child: const Text('Ajustar al saldo de Binance'),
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
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PendingList(
            statusFilter: const [
              TransactionProposalStatus.pending,
              TransactionProposalStatus.duplicate,
            ],
            emptyMessage:
                'No hay movimientos por revisar.\nLas capturas apareceran aqui.',
            onRefresh: _onRefresh,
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
    );
  }
}

class _PendingList extends StatelessWidget {
  const _PendingList({
    required this.statusFilter,
    required this.emptyMessage,
    required this.onRefresh,
  });

  final List<TransactionProposalStatus> statusFilter;
  final String emptyMessage;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PendingImportInDB>>(
      stream: PendingImportService.instance.getPendingImports(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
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

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: items.length,
            itemBuilder: (context, index) {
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
      ),
    );
  }

  void _openReview(BuildContext context, PendingImportInDB item) {
    RouteUtils.pushRoute(ProposalReviewPage(pendingImport: item));
  }
}
