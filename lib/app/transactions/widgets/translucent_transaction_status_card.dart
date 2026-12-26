import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/theme.dart';

class TranslucentTransactionStatusCard extends StatelessWidget {
  const TranslucentTransactionStatusCard({
    super.key,
    required this.color,
    required this.body,
    required this.icon,
    required this.title,
    this.initiallyExpanded = false,
  });

  final Color color;
  final Widget body;
  final IconData? icon;
  final String title;

  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(getCardBorderRadius()),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        leading: Icon(icon, size: 24, color: color),
        shape: shape,
        collapsedShape: shape,
        backgroundColor: color.withValues(alpha: 0.125),
        collapsedBackgroundColor: color.withValues(alpha: 0.125),
        iconColor: color,
        collapsedIconColor: color,
        initiallyExpanded: initiallyExpanded,
        children: [body],
      ),
    );
  }
}
