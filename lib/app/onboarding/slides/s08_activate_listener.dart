import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nitido/app/onboarding/theme/v3_tokens.dart';
import 'package:nitido/app/onboarding/widgets/v3_notif_access_mockup.dart';
import 'package:nitido/app/onboarding/widgets/v3_slide_template.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/capture/device_quirks_service.dart';
import 'package:nitido/core/services/auto_import/capture/permission_coordinator.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class Slide08ActivateListener extends StatefulWidget {
  const Slide08ActivateListener({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<Slide08ActivateListener> createState() =>
      _Slide08ActivateListenerState();
}

class _Slide08ActivateListenerState extends State<Slide08ActivateListener>
    with WidgetsBindingObserver {
  bool _granted = false;

  /// Tracks whether the user has tapped "Activar ahora" (which leaves the
  /// app to the system settings screen). When the app resumes and we detect
  /// the permission is now granted, we auto-advance to the next slide so the
  /// user doesn't need to tap a second button.
  bool _awaitingResumeAfterActivate = false;
  OemQuirk _quirk = OemQuirk.none;
  List<QuirkInstruction> _quirkInstructions = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermission();
    _detectQuirk();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissionAndMaybeAdvance();
    }
  }

  Future<void> _refreshPermission() async {
    final result = await PermissionCoordinator.instance.check();
    if (!mounted) return;
    setState(() => _granted = result.notificationListener);
  }

  /// Re-check the permission after the app resumes. If the user came back
  /// from the system settings screen with the permission granted, we
  /// auto-advance to the next slide. Otherwise we just refresh the UI so
  /// the pulsing Nitido row keeps reflecting the current state.
  Future<void> _refreshPermissionAndMaybeAdvance() async {
    final result = await PermissionCoordinator.instance.check();
    if (!mounted) return;
    final granted = result.notificationListener;
    setState(() => _granted = granted);
    if (granted && _awaitingResumeAfterActivate) {
      _awaitingResumeAfterActivate = false;
      await _advanceGranted();
    }
  }

  /// The user has given the access to have this working, so it is turned on.
  Future<void> _advanceGranted() async {
    await AutoImportController.instance.enableNotifications();
    if (!mounted) return;
    widget.onNext();
  }

  Future<void> _detectQuirk() async {
    final q = await DeviceQuirksService.instance.detect();
    if (!mounted) return;
    setState(() {
      _quirk = q;
      _quirkInstructions = DeviceQuirksService.instance.instructionsFor(q);
    });
  }

  Future<void> _activate() async {
    _awaitingResumeAfterActivate = true;
    try {
      await DeviceQuirksService.instance.openNotificationListenerSettings();
    } on PlatformException {
      await DeviceQuirksService.instance.openAppDetails();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Abrí la configuración de la app. Busca "Notificaciones" y habilita Nitido.',
          ),
        ),
      );
    }
  }

  Future<void> _skip() async {
    await UserSettingService.instance.setItem(
      SettingKey.notifListenerEnabled,
      '0',
    );
    if (!mounted) return;
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return V3SlideTemplate(
      primaryLabel: _granted ? 'Siguiente' : 'Activar ahora',
      onPrimary: _granted ? _advanceGranted : _activate,
      secondaryLabel: _granted ? null : 'Omitir',
      onSecondary: _granted ? null : _skip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Activa la lectura de avisos',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: V3Tokens.spaceMd),
          Text(
            Translations.of(context).onboarding.auto_import.listener_descr,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: V3Tokens.space24),
          // V3MiniPhone shell (300x300) showing a mock of the Android
          // "Acceso a notificaciones" settings screen. Nitido appears at
          // the top with a pulsing accent halo (or a static check when the
          // permission is already granted), and the other apps are faded
          // out so the user's eye lands on the action they need to take.
          Align(
            alignment: Alignment.topCenter,
            child: V3NotifAccessMockup(granted: _granted),
          ),
          const SizedBox(height: V3Tokens.space16),
          if (_quirkInstructions.isNotEmpty) ...[
            _OemInstructions(quirk: _quirk, instructions: _quirkInstructions),
            const SizedBox(height: V3Tokens.space16),
          ],
        ],
      ),
    );
  }
}

class _OemInstructions extends StatelessWidget {
  const _OemInstructions({required this.quirk, required this.instructions});

  final OemQuirk quirk;
  final List<QuirkInstruction> instructions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(V3Tokens.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(V3Tokens.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 18),
              const SizedBox(width: V3Tokens.spaceXs),
              Text(
                'Pasos extra en ${quirk.name.toUpperCase()}',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: V3Tokens.spaceXs),
          for (final step in instructions) ...[
            Text(
              step.titleEs,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              step.descEs,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: V3Tokens.spaceXs),
          ],
          TextButton.icon(
            onPressed: DeviceQuirksService.instance.openAutostartSettings,
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(
              Translations.of(context).onboarding.auto_import.open_extra_steps,
            ),
          ),
        ],
      ),
    );
  }
}
