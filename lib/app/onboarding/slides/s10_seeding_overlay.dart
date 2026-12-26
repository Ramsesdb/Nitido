import 'package:flutter/material.dart';
import 'package:nitido/app/onboarding/theme/v3_tokens.dart';
import 'package:nitido/app/onboarding/widgets/v3_seeding_overlay.dart';
import 'package:nitido/core/database/utils/personal_ve_seeders.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Theatrical seeding slide. Calls `PersonalVESeeder.seedAll` and waits for
/// both the seeding future and a 500 ms minimum visual delay before advancing.
/// The seeder does nothing if there are accounts already, and saves nothing if
/// it fails, so it is safe to run it again.
class Slide10SeedingOverlay extends StatefulWidget {
  const Slide10SeedingOverlay({
    super.key,
    required this.selectedBankIds,
    required this.onDone,
    this.alsoUsdForBank = const <String, bool>{},
    this.currencyMode = 'USD',
  });

  final Set<String> selectedBankIds;

  /// Per-bank "also USD" flags (key = bank id). Only populated when the
  /// user picked DUAL in s02 and toggled the sub-row on a bank with
  /// `supportsBoth = true`. Forwarded to the seeder so it creates a
  /// second USD account in addition to the native VES one.
  final Map<String, bool> alsoUsdForBank;

  /// Currency selection from s02 — `'USD'`, `'VES'` or `'DUAL'`. Forwarded
  /// to the seeder so it can auto-create both VES+USD accounts for
  /// Venezuelan banks when the user picked USD.
  final String currencyMode;

  final VoidCallback onDone;

  @override
  State<Slide10SeedingOverlay> createState() => _Slide10SeedingOverlayState();
}

class _Slide10SeedingOverlayState extends State<Slide10SeedingOverlay> {
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _runSeeding();
  }

  Future<void> _runSeeding() async {
    try {
      await Future.wait<void>([
        PersonalVESeeder.seedAll(
          selectedBankIds: widget.selectedBankIds.toList(),
          alsoUsdForBank: widget.alsoUsdForBank,
          currencyMode: widget.currencyMode,
        ),
        Future<void>.delayed(const Duration(milliseconds: 500)),
      ]);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Onboarding seed failed');
      if (mounted) setState(() => _hasError = true);
      return;
    }

    if (!mounted) return;
    widget.onDone();
  }

  void _retry() {
    setState(() => _hasError = false);
    _runSeeding();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return _buildError(context);

    return const V3SeedingOverlay(
      title: 'Preparando tu Nitido…',
      subtitle:
          'Creamos tus cuentas y categorías iniciales. Tomará un momento.',
    );
  }

  Widget _buildError(BuildContext context) {
    final texts = t.onboarding.seeding_error;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(V3Tokens.space24),
        child: Column(
          children: [
            Text(
              texts.title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: V3Tokens.spaceMd),
            Text(
              texts.message,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: V3Tokens.space24),
            FilledButton(onPressed: _retry, child: Text(texts.retry)),
            const SizedBox(height: V3Tokens.spaceMd),
            TextButton(
              onPressed: widget.onDone,
              child: Text(t.ui_actions.continue_text),
            ),
          ],
        ),
      ),
    );
  }
}
