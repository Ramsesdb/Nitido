import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nitido/core/presentation/theme.dart';

/// The frame of the screens before the app: the background of the theme, with
/// status and navigation bars that can be read over it.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icons = theme.brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: icons,
        statusBarBrightness: theme.brightness,
        systemNavigationBarColor: theme.scaffoldBackgroundColor,
        systemNavigationBarIconBrightness: icons,
      ),
      child: Scaffold(body: SafeArea(child: body)),
    );
  }
}

/// The [content] in the middle and the [actions] at the bottom. All of it
/// scrolls when it does not fit, as with a very large text.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    this.leading,
    required this.content,
    this.actions = const [],
  });

  /// Shown at the top, like a back button.
  final Widget? leading;

  final Widget content;

  /// Buttons and notices, as wide as the screen.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (leading != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: leading,
                ),
              Expanded(child: Center(child: content)),
              for (final action in actions) ...[
                const SizedBox(height: 12),
                action,
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

/// The main action of a screen, with a spinner while it works.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Shown after the label.
  final IconData? icon;

  final bool loading;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: loading ? null : onPressed,
    iconAlignment: IconAlignment.end,
    icon: loading
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : icon == null
        ? null
        : Icon(icon, size: 18),
    label: Text(label, textAlign: TextAlign.center),
  );
}

/// Why something could not be done.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(getCardBorderRadius()),
        border: Border.all(color: colors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.onErrorContainer, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
