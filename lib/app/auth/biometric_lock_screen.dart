import 'package:flutter/material.dart';
import 'package:nitido/app/auth/auth_widgets.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
import 'package:nitido/core/presentation/widgets/nitido_animated_logo.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Full-screen lock shown on app launch and when returning to the app. See
/// [AppLockService].
///
/// Behavior:
/// - Automatically triggers biometric prompt on load.
/// - Falls back to device PIN/pattern/password if biometrics aren't enrolled.
/// - If the device has NO security at all, calls [onAuthenticated] immediately.
/// - Shows a retry button on failure.
class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({super.key, required this.onAuthenticated});

  /// Called once the user successfully authenticates (or device has no security).
  final VoidCallback onAuthenticated;

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  bool _isAuthenticating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Delay slightly so the UI renders before the system dialog appears.
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _errorMessage = null;
    });

    final result = await AppLockService.instance.authenticate(
      t.settings.security.biometric.reason,
    );
    if (!mounted) return;

    switch (result) {
      case DeviceAuthResult.success || DeviceAuthResult.noCredentials:
        // Without credentials, the user would be locked out forever
        widget.onAuthenticated();
      case DeviceAuthResult.failed:
        setState(() {
          _errorMessage = t.settings.security.biometric.failed;
          _isAuthenticating = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Its background is opaque: nothing of the app can be seen behind. There is
    // no overlay above this screen, so it can not have tooltips
    return AuthScaffold(
      body: AuthLayout(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NitidoAnimatedLogo(
              showIcon: true,
              fontSize: 40,
              iconSize: 96,
              subtitle: t.settings.security.biometric.tap_to_unlock,
              animateIn: false,
            ),
            const SizedBox(height: 40),
            SizedBox.square(
              dimension: 88,
              child: Center(
                child: _isAuthenticating
                    ? const SizedBox.square(
                        dimension: 56,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : IconButton.filled(
                        onPressed: _authenticate,
                        iconSize: 48,
                        padding: const EdgeInsets.all(20),
                        icon: const Icon(Icons.fingerprint),
                      ),
              ),
            ),
            if (_errorMessage case final message?) ...[
              const SizedBox(height: 24),
              AuthErrorBanner(message),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _authenticate,
                child: Text(t.ui_actions.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
