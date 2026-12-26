import 'package:flutter/material.dart';
import 'package:nitido/app/auth/biometric_lock_screen.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';

/// Shows the lock screen over the app, that keeps its state: the open screens
/// and what the user was typing.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final _service = AppLockService.instance;

  /// Whether to cover the content because the app is not in use, so it does not
  /// appear in the list of recent apps
  bool _isCovered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.isLocked.addListener(_onLockChanged);
  }

  @override
  void dispose() {
    _service.isLocked.removeListener(_onLockChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onLockChanged() {
    if (_service.isLocked.value) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _service.didChangeAppLifecycleState(state);

    final isCovered = _service.isEnabled && state != AppLifecycleState.resumed;
    if (isCovered != _isCovered) setState(() => _isCovered = isCovered);
  }

  /// The back gesture of Android 14 goes straight to the pages that have the
  /// predictive transition, without asking anyone: they lose it while locked.
  static const _noBackGesture = PageTransitionsTheme(
    builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ValueListenableBuilder(
      valueListenable: _service.isLocked,
      child: widget.child,
      builder: (context, isLocked, child) => Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: isLocked,
            child: Offstage(
              offstage: isLocked,
              child: Theme(
                data: isLocked
                    ? theme.copyWith(pageTransitionsTheme: _noBackGesture)
                    : theme,
                child: child!,
              ),
            ),
          ),
          if (isLocked)
            // With its own messenger, so it does not show the messages of the app
            ScaffoldMessenger(
              child: BiometricLockScreen(
                onAuthenticated: () => _service.isLocked.value = false,
              ),
            )
          else if (_isCovered)
            ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
        ],
      ),
    );
  }
}
