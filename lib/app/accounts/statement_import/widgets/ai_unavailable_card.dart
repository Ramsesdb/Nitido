import 'package:flutter/material.dart';
import 'package:nitido/app/settings/pages/ai/ai_settings.page.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Tells the user why a statement can not be read, and where to solve it
class AiUnavailableCard extends StatelessWidget {
  const AiUnavailableCard({super.key, this.onSettingsClosed});

  final VoidCallback? onSettingsClosed;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InlineInfoCard(
          mode: InlineInfoCardMode.warn,
          text: t.statement_import.ai_unavailable,
        ),
        TextButton(
          onPressed: () async {
            await RouteUtils.pushRoute(const AiSettingsPage());
            onSettingsClosed?.call();
          },
          child: Text(t.statement_import.ai_settings_cta),
        ),
      ],
    );
  }
}
