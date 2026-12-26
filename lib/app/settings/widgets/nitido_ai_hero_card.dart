import 'package:flutter/material.dart';
import 'package:nitido/app/settings/pages/ai/ai_settings.page.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The entry to the settings of the assistant.
class NitidoAiHeroCard extends StatelessWidget {
  const NitidoAiHeroCard({super.key});

  String _providerLabel(String? providerId) {
    switch (providerId) {
      case 'nexus':
        return 'Nexus';
      case 'openai':
        return 'OpenAI';
      case 'anthropic':
        return 'Anthropic';
      case 'gemini':
        return 'Gemini';
      default:
        return providerId ?? 'Nexus';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).more.ai;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final decoration = cardSurfaceDecoration(context);

    final aiEnabled = appStateSettings[SettingKey.nexusAiEnabled] == '1';
    final provider = _providerLabel(
      appStateSettings[SettingKey.activeAiProvider],
    );

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: decoration.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => RouteUtils.pushRoute(const AiSettingsPage()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    size: 20,
                    color: colors.primary,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(
                        t.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        // The key has single braces: slang leaves them
                        aiEnabled
                            ? t.active_with.replaceAll('{provider}', provider)
                            : t.configure,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
