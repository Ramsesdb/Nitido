import 'package:flutter/material.dart';
import 'package:nitido/app/transactions/animate_fab.dart';
import 'package:nitido/core/presentation/helpers/empty_app_bar.dart';
import 'package:nitido/core/utils/app_utils.dart';

class PageFramework extends StatelessWidget {
  const PageFramework({
    super.key,
    this.title,
    this.tabBar,
    this.appBarActions,
    this.appBarBuilder,
    this.appBarBackgroundColor,
    this.appBarForegroundColor,
    this.appBarScrolledUnderElevation,
    this.enableAppBar = true,
    this.largeTitle = false,
    this.persistentFooterButtons,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    required this.body,
    this.bottomNavigationBar,
  }) : assert(!largeTitle || (tabBar == null && appBarBuilder == null));

  final String? title;
  final TabBar? tabBar;
  final List<Widget>? appBarActions;
  final PreferredSizeWidget Function(
    String title,
    TabBar? tabBar,
    List<Widget>? appBarActions,
  )?
  appBarBuilder;
  final Color? appBarBackgroundColor;
  final Color? appBarForegroundColor;

  /// Zero keeps the [appBarBackgroundColor] without a tint when the [body] is
  /// scrolled.
  final double? appBarScrolledUnderElevation;
  final bool enableAppBar;

  /// The [title] is big at the top of the page, and goes into the bar when the
  /// [body] is scrolled. The scrollable of the body must use the primary scroll
  /// controller.
  final bool largeTitle;
  final List<Widget>? persistentFooterButtons;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget body;
  final Widget? bottomNavigationBar;

  Widget _buildBody() {
    if (!enableAppBar || !largeTitle) return body;

    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverAppBar.medium(
          // A title that wraps only shows its last line, so shrink it instead
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(title ?? ''),
          ),
          backgroundColor: appBarBackgroundColor,
          foregroundColor: appBarForegroundColor,
          actions: appBarActions,
        ),
      ],
      body: body,
    );
  }

  PreferredSizeWidget? _buildAppBar() {
    if (enableAppBar && !largeTitle) {
      if (appBarBuilder != null) {
        return appBarBuilder!(title ?? '', tabBar, appBarActions);
      }

      return AppBar(
        key: ValueKey('AppBar_${title ?? ''}'),
        title: Text(title ?? ''),
        bottom: tabBar,
        backgroundColor: appBarBackgroundColor,
        foregroundColor: appBarForegroundColor,
        scrolledUnderElevation: appBarScrolledUnderElevation,
        actions: appBarActions,
      );
    }

    if (!enableAppBar && appBarBackgroundColor != null) {
      return EmptyAppBar(
        key: ValueKey('empty_app_bar_$appBarBackgroundColor'),
        color: appBarBackgroundColor!,
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = MediaQuery.removePadding(
      context: context,
      removeLeft: !AppUtils.isMobileLayout(context),
      removeRight: !AppUtils.isMobileLayout(context),
      child: Scaffold(
        appBar: _buildAppBar(),
        persistentFooterButtons: persistentFooterButtons,
        floatingActionButton: AnimateFABDelayed(fab: floatingActionButton),
        floatingActionButtonLocation: floatingActionButtonLocation,
        bottomNavigationBar: bottomNavigationBar,
        body: _buildBody(),
      ),
    );

    return PageNavigationFrameworkSafeArea(child: scaffold);
  }
}

class PageNavigationFrameworkSafeArea extends StatelessWidget {
  const PageNavigationFrameworkSafeArea({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final devicePadding = MediaQuery.paddingOf(context);
    double rightPaddingSafeArea = devicePadding.right;
    bool hasRightSafeArea = rightPaddingSafeArea > 0;
    double leftPaddingSafeArea = devicePadding.left;
    bool hasLeftSafeArea =
        leftPaddingSafeArea > 0 && AppUtils.isMobileLayout(context);

    // Only enable left safe area if no navigation sidebar
    return Stack(
      children: [
        hasRightSafeArea || hasLeftSafeArea
            ? Container(color: Theme.of(context).colorScheme.surface)
            : SizedBox.shrink(),
        hasRightSafeArea || hasLeftSafeArea
            ? Container(
                padding: EdgeInsets.only(
                  right: hasRightSafeArea ? rightPaddingSafeArea : 0,
                  left: hasLeftSafeArea ? leftPaddingSafeArea : 0,
                ),
                child: child,
              )
            : child,
        hasRightSafeArea
            ? Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: rightPaddingSafeArea,
                  color: Theme.of(context).colorScheme.surface,
                ),
              )
            : SizedBox.shrink(),
        hasLeftSafeArea
            ? Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: leftPaddingSafeArea,
                  color: Theme.of(context).colorScheme.surface,
                ),
              )
            : SizedBox.shrink(),
      ],
    );
  }
}
