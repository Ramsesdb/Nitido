import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:nitido/app/chat/nitido_chat.page.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/ai/spending_insights_service.dart';

class AiHubPage extends StatefulWidget {
  const AiHubPage({super.key});

  @override
  State<AiHubPage> createState() => _AiHubPageState();
}

class _AiHubPageState extends State<AiHubPage> {
  late Future<SpendingInsightsResult?> _insightsFuture;

  @override
  void initState() {
    super.initState();
    _insightsFuture = _loadInsights();
  }

  Future<SpendingInsightsResult?> _loadInsights({bool forceRefresh = false}) {
    return SpendingInsightsService.instance.generateInsights(
      periodState: const DatePeriodState(),
      forceRefresh: forceRefresh,
    );
  }

  void _refresh() {
    setState(() {
      _insightsFuture = _loadInsights(forceRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final aiEnabled = appStateSettings[SettingKey.nexusAiEnabled] == '1';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          spacing: 10,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 20,
                color: cs.primary,
              ),
            ),
            const Text('Niti'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualizar insights',
          ),
        ],
      ),
      body: !aiEnabled
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      size: 64,
                      color: cs.outlineVariant,
                    ),
                    Text(
                      'IA deshabilitada',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Activa Niti en Configuracion para ver insights y usar el chat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Chat card
                _buildChatCard(cs),
                const SizedBox(height: 12),
                // Insights section
                _buildInsightsSection(cs),
              ],
            ),
    );
  }

  Widget _buildChatCard(ColorScheme cs) {
    final decoration = cardSurfaceDecoration(context);

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: decoration.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => RouteUtils.pushRoute(const NitidoChatPage()),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.chat_rounded, color: cs.primary, size: 22),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      const Text(
                        'Chat financiero',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Pregunta sobre tus cuentas, gastos y transacciones',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsSection(ColorScheme cs) {
    return CardWithHeader(
      title: 'Insights del mes',
      bodyPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      body: FutureBuilder<SpendingInsightsResult?>(
        future: _insightsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    CircularProgressIndicator(strokeWidth: 2),
                    Text('Analizando tus gastos...'),
                  ],
                ),
              ),
            );
          }

          final result = snapshot.data;
          if (result == null) {
            return Row(
              spacing: 12,
              children: [
                Icon(Icons.info_outline_rounded, color: cs.onSurfaceVariant),
                Expanded(
                  child: Text(
                    'No hay suficientes datos para generar insights este mes.',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            );
          }

          return MarkdownBody(
            data: result.text,
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(color: cs.onSurface, fontSize: 15, height: 1.5),
              strong: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w700,
              ),
              tableHead: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              tableBody: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              tableBorder: TableBorder.all(
                color: cs.outlineVariant,
                width: 0.5,
              ),
              tableCellsPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              listBullet: TextStyle(color: cs.primary, fontSize: 15),
              blockSpacing: 8,
            ),
          );
        },
      ),
    );
  }
}
