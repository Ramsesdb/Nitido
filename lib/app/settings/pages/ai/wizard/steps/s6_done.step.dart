import 'package:flutter/material.dart';
import 'package:nitido/app/onboarding/theme/v3_tokens.dart';
import 'package:nitido/app/settings/pages/ai/wizard/widgets/wizard_scaffold.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/ai/ai_credentials.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Step 6 — success screen confirming the active provider + model.
///
/// Visuals match `s11_ready` from the onboarding flow: large display
/// title, accent underline bar, summary blurb, then the switches of the
/// features. They are off until the user turns them on, because they send
/// financial data to the provider, and are saved when finishing. The
/// final action pair lets the user either close the wizard or go back to
/// step 2 to configure another provider.
class S6DoneStep extends StatefulWidget {
  const S6DoneStep({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.credentials,
    required this.effectiveModel,
    required this.onFinish,
    required this.onConfigureAnother,
  });

  final int currentStep;
  final int totalSteps;
  final AiCredentials credentials;

  /// The model id that the dispatcher will actually use — resolved through
  /// `AiService.resolveEffectiveModel` so the user sees the same value the
  /// API will see (handles "free-text Nexus" + "stale dropdown fallback").
  final String effectiveModel;

  final VoidCallback onFinish;
  final VoidCallback onConfigureAnother;

  @override
  State<S6DoneStep> createState() => _S6DoneStepState();
}

class _S6DoneStepState extends State<S6DoneStep> {
  final _isOn = {
    for (final key in const [
      SettingKey.nexusAiEnabled,
      SettingKey.aiCategorizationEnabled,
      SettingKey.aiChatEnabled,
    ])
      key: appStateSettings[key] == '1',
  };

  Future<void> _finish() async {
    for (final MapEntry(:key, :value) in _isOn.entries) {
      await UserSettingService.instance.setItem(key, value ? '1' : '0');
    }
    if (mounted) widget.onFinish();
  }

  Widget _buildSwitch(SettingKey key, String title, String subtitle) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: _isOn[key]!,
        onChanged:
            key == SettingKey.nexusAiEnabled ||
                _isOn[SettingKey.nexusAiEnabled]!
            ? (value) => setState(() => _isOn[key] = value)
            : null,
        title: Text(title),
        subtitle: Text(subtitle),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    final double computed = width * 0.18;
    final provider = widget.credentials.providerType.displayName;
    final texts = t.nitido_ai;
    final double heroSize = computed.clamp(56.0, 80.0).toDouble();

    return WizardScaffold(
      currentStep: widget.currentStep,
      totalSteps: widget.totalSteps,
      // Last step has nothing useful to go back to (re-running the test
      // step would be confusing). The "Configurar otro" CTA gives the
      // user an explicit return path to step 2 if they want.
      showBack: false,
      primaryLabel: 'Empezar a usar nitido',
      onPrimary: _finish,
      secondaryLabel: 'Otro proveedor',
      onSecondary: widget.onConfigureAnother,
      secondaryLeadingIcon: Icons.add_circle_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: V3Tokens.space16),
          Text(
            'Tu IA\nestá lista',
            style: V3Tokens.displayStyle(
              size: heroSize,
              letterSpacing: -3.5,
              height: 0.95,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: V3Tokens.space16),
          Container(
            width: 64,
            height: 3,
            decoration: BoxDecoration(
              color: V3Tokens.accent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: V3Tokens.space24),
          Text(
            'Vamos a usar $provider con el modelo ${widget.effectiveModel} para todas las funciones de IA.',
            style: V3Tokens.uiStyle(
              size: 14,
              weight: FontWeight.w500,
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: V3Tokens.space24),

          // Visual summary card — provider + model + active pill.
          _SummaryCard(providerName: provider, model: widget.effectiveModel),

          const SizedBox(height: V3Tokens.space24),
          Text(texts.wizard_choose_features),
          _buildSwitch(
            SettingKey.nexusAiEnabled,
            texts.wizard_feature_ai,
            texts.wizard_feature_ai_hint(provider: provider),
          ),
          _buildSwitch(
            SettingKey.aiCategorizationEnabled,
            texts.wizard_feature_categorization,
            texts.wizard_feature_categorization_hint,
          ),
          _buildSwitch(
            SettingKey.aiChatEnabled,
            texts.wizard_feature_chat,
            texts.wizard_feature_chat_hint,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.providerName, required this.model});

  final String providerName;
  final String model;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(V3Tokens.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(V3Tokens.radiusMd),
        border: Border.all(
          color: V3Tokens.accent.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: V3Tokens.accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(V3Tokens.radiusMd),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.auto_awesome,
              color: V3Tokens.accent,
              size: 22,
            ),
          ),
          const SizedBox(width: V3Tokens.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  providerName,
                  style: V3Tokens.uiStyle(
                    size: 15,
                    weight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  model,
                  style: V3Tokens.uiStyle(
                    size: 13,
                    weight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: V3Tokens.accent,
              borderRadius: BorderRadius.circular(V3Tokens.radiusPill),
            ),
            child: Text(
              'Activo',
              style: V3Tokens.uiStyle(
                size: 11,
                weight: FontWeight.w800,
                color: const Color(0xFF0A0A0A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
