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

/// The [content] in the middle and the [actions] at the bottom, that stay on
/// the screen. What does not fit scrolls, with a scrollbar that shows it.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    this.leading,
    required this.content,
    this.actions = const [],
  });

  /// Shown at the top, like a back button.
  final Widget? leading;

  /// It gets at least the height that is left, so it can fill it.
  final Widget content;

  /// Buttons and notices, as wide as the screen.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leading != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: leading,
            ),
          ),
        Expanded(
          child: _ScrollbarWhenNeeded(
            builder: (controller) => CustomScrollView(
              controller: controller,
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      leading == null ? 16 : 0,
                      24,
                      actions.isEmpty ? 24 : 12,
                    ),
                    child: Center(child: content),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (actions.isNotEmpty)
          // With a very large text they scroll too, to not hide all the content
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.6),
            child: _ScrollbarWhenNeeded(
              builder: (controller) => SingleChildScrollView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, action) in actions.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      action,
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// A scrollbar that is always there while there is something to scroll.
class _ScrollbarWhenNeeded extends StatefulWidget {
  const _ScrollbarWhenNeeded({required this.builder});

  final Widget Function(ScrollController controller) builder;

  @override
  State<_ScrollbarWhenNeeded> createState() => _ScrollbarWhenNeededState();
}

class _ScrollbarWhenNeededState extends State<_ScrollbarWhenNeeded> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controller,
    thumbVisibility: true,
    child: widget.builder(_controller),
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
