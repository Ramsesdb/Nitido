import 'package:flutter/material.dart';
import 'package:nitido/app/auth/auth_widgets.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/fit_words.dart';
import 'package:nitido/core/services/auto_import/capture/device_quirks_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// How to allow the restricted settings, that Android asks for before giving
/// the access to the notifications to an app installed outside the store. The
/// same steps as `V3RestrictedSettingsStep` of the onboarding, with the buttons
/// and cards of the app.
class RestrictedSettingsStep extends StatefulWidget {
  const RestrictedSettingsStep({
    super.key,
    required this.onContinue,
    required this.onOpenAppInfo,
  });

  /// To skip the step, or once the user says that it is done.
  final VoidCallback onContinue;

  /// Opens the page of the app in the settings of Android.
  final VoidCallback onOpenAppInfo;

  @override
  State<RestrictedSettingsStep> createState() => _RestrictedSettingsStepState();
}

class _RestrictedSettingsStepState extends State<RestrictedSettingsStep>
    with WidgetsBindingObserver {
  bool _didOpenAppInfo = false;

  /// After coming back, the main button goes on instead of opening the settings
  /// again: the app can not know whether they were allowed.
  bool _isBack = false;

  /// Xiaomi, Redmi and POCO have this setting in another place
  bool _isXiaomi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DeviceQuirksService.instance.getDeviceVendor().then((vendor) {
      if (mounted) setState(() => _isXiaomi = vendor == 'xiaomi');
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _didOpenAppInfo) {
      setState(() => _isBack = true);
    }
  }

  void _openAppInfo() {
    _didOpenAppInfo = true;
    widget.onOpenAppInfo();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colors = theme.colorScheme;
    final copy = Translations.of(context).onboarding.restricted_settings;

    final steps = [
      _isXiaomi ? copy.step1_xiaomi : copy.step1,
      _isXiaomi ? copy.step2_xiaomi : copy.step2,
      copy.step3,
    ];

    return AuthLayout(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FitWords(
            minScale: 0.5,
            child: Text(
              copy.title,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            copy.subtitle,
            style: textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          // A Xiaomi has the setting at the bottom of the page, not in the menu
          if (!_isXiaomi) ...[
            const _AppInfoDrawing(),
            const SizedBox(height: 12),
          ],
          DecoratedBox(
            decoration: cardSurfaceDecoration(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                children: [
                  for (final (i, step) in steps.indexed)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 26,
                              minHeight: 26,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(step, style: textTheme.bodyLarge),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        AuthPrimaryButton(
          label: _isBack ? copy.cta_done : copy.cta_primary,
          icon: Icons.arrow_forward,
          onPressed: _isBack ? widget.onContinue : _openAppInfo,
        ),
        OutlinedButton(
          onPressed: widget.onContinue,
          child: Text(copy.cta_skip, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

/// The top of the page of the app in the settings of Android, to show where the
/// menu of the first step is.
class _AppInfoDrawing extends StatelessWidget {
  const _AppInfoDrawing();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // A picture: nothing to read, and it does not grow with the texts
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: DecoratedBox(
          decoration: cardSurfaceDecoration(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
            child: Row(
              children: [
                Icon(Icons.arrow_back, color: colors.onSurfaceVariant),
                const SizedBox(width: 16),
                Expanded(
                  child: Text('Nitido', style: theme.textTheme.titleMedium),
                ),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
