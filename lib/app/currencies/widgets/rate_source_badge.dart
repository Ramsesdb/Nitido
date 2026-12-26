import 'package:flutter/material.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';

/// Small label that says where an exchange rate comes from.
class RateSourceBadge extends StatelessWidget {
  const RateSourceBadge({super.key, required this.rawSource});

  final String? rawSource;

  @override
  Widget build(BuildContext context) {
    final source = RateSource.fromDb(rawSource);

    final color = switch (source) {
      RateSource.bcv => Colors.green,
      RateSource.paralelo => Colors.orange,
      RateSource.autoFrankfurter => Theme.of(context).colorScheme.primary,
      RateSource.manual => Colors.blueGrey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        source.displayName,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
