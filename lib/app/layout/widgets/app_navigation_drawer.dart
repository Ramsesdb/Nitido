import 'package:flutter/material.dart';
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/app/layout/window_bar.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/widgets/user_profile_builder.dart';
import 'package:nitido/core/routes/destinations.dart';
import 'package:nitido/core/utils/app_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Sidebar navigation drawer used in desktop layouts only
class SideNavigationDrawer extends StatelessWidget {
  const SideNavigationDrawer({
    super.key,
    required this.selectedIndex,
    this.onDestinationSelected,
    required this.drawerActions,
  });

  final int selectedIndex;
  final List<MainMenuDestination> drawerActions;
  final void Function(int)? onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return DrawerTheme(
      data: const DrawerThemeData(shape: RoundedRectangleBorder()),
      child: NavigationDrawer(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        backgroundColor: getWindowBackgroundColor(context),
        indicatorColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        header: SizedBox(height: AppUtils.isDesktop ? 8 : 12),
        footer: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: UserProfileBuilder(
            builder: (context, userName, avatar) => Row(
              spacing: 12,
              children: [
                UserAvatarDisplay(
                  avatar: avatar,
                  backgroundColor: AppColors.of(
                    context,
                  ).onConsistentPrimary.darken(0.25),
                  border: Border.all(
                    width: 2,
                    color: AppColors.of(context).onConsistentPrimary,
                  ),
                ),
                Expanded(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(0),
                    title: Text(
                      userName ?? 'User',
                      softWrap: false,
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontSize: 18,
                        overflow: TextOverflow.fade,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    subtitle: Text(
                      Translations.of(context).home.thanks_for_trusting,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        children: List.generate(drawerActions.length, (index) {
          final item = drawerActions[index];

          return item.toNavigationDrawerDestinationWidget();
        }),
      ),
    );
  }
}
