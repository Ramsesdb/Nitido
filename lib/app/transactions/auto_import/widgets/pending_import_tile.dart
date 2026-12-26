import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/transactions/auto_import/widgets/proposal_status_chip.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// An amount of the auto-import, as the inbox writes it.
String formatImportMoney(double amount, String currency) {
  final formatted = NumberFormat('#,##0.00######', 'es_VE').format(amount);

  if (currency == 'VES') return 'Bs. $formatted';
  if (currency == 'USD') return '\$$formatted';
  return '$formatted $currency';
}

/// A list tile representing a single pending import proposal.
class PendingImportTile extends StatelessWidget {
  const PendingImportTile({
    super.key,
    required this.pendingImport,
    this.onTap,
    this.onLongPress,
    this.isSelected,
  });

  final PendingImportInDB pendingImport;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Null when the user is not selecting several.
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    final status = TransactionProposalStatus.fromDbValue(pendingImport.status);
    final channel = CaptureChannel.fromDbValue(pendingImport.channel);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: isSelected == null
            ? _buildChannelIcon(channel, context)
            : Checkbox(value: isSelected, onChanged: (_) => onTap?.call()),
        // It says the amount
        title: BlurBasedOnPrivateMode(
          fontSize: 14,
          child: Text(
            _buildTitle(context),
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ),
        // The status goes below: beside them it left no room for the amount
        // with a large text
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              _buildSubtitle(context, channel),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            // Smaller rather than cut, with the biggest text
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ProposalStatusChip(status: status),
            ),
          ],
        ),
        selected: isSelected ?? false,
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }

  Widget _buildChannelIcon(CaptureChannel channel, BuildContext context) {
    final (icon, color) = switch (channel) {
      CaptureChannel.sms => (Icons.sms_outlined, Colors.blue),
      CaptureChannel.notification => (
        Icons.notifications_outlined,
        Colors.purple,
      ),
      CaptureChannel.api => (Icons.sync, Colors.teal),
      CaptureChannel.receiptImage => (Icons.receipt_long, Colors.orange),
      CaptureChannel.voice => (Icons.mic_none_rounded, Colors.deepPurple),
      CaptureChannel.ai => (Icons.auto_awesome, Colors.indigo),
      CaptureChannel.unknown => (Icons.help_outline, Colors.grey),
    };

    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(icon, color: color, size: 20),
    );
  }

  String _buildTitle(BuildContext context) {
    final amount = formatImportMoney(
      pendingImport.amount,
      pendingImport.currencyId,
    );
    if (pendingImport.type != 'T') {
      final verb = pendingImport.type == 'I' ? 'Recibiste' : 'Pagaste';
      return '$verb $amount';
    }

    final t = Translations.of(context).pending_imports;
    final received = _received();
    return received == null
        ? t.transfer_tile_unknown(sent: amount)
        : t.transfer_tile(sent: amount, received: received);
  }

  /// What arrives of a transfer, when its currency is known.
  String? _received() {
    final value = pendingImport.valueInDestiny;
    final order = P2pOrder.tryParse(pendingImport.rawText);
    if (value == null || order == null) return null;
    return formatImportMoney(value, order.isSale ? order.fiat : 'USD');
  }

  String _buildSubtitle(BuildContext context, CaptureChannel channel) {
    final counterparty = pendingImport.counterpartyName ?? 'Sin contraparte';

    // What an AI writes is usually of other days
    if (channel == CaptureChannel.ai) {
      final date = DateFormat('dd/MM/yyyy').format(pendingImport.date);
      final label = Translations.of(context).ai_paste.added_by_ai;
      return '$counterparty  -  $date  ·  $label';
    }

    final relativeDate = _formatRelativeDate(pendingImport.createdAt);
    return '$counterparty  -  $relativeDate';
  }

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'ahora';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'hace ${diff.inHours} h';
    if (diff.inDays < 7) return 'hace ${diff.inDays} d';
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
