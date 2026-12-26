import 'package:flutter/material.dart';
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/app/settings/widgets/edit_profile_modal.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/user_profile_builder.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({super.key});

  @override
  Widget build(BuildContext context) => UserProfileBuilder(builder: _buildCard);

  Widget _buildCard(BuildContext context, String? userName, String? avatar) {
    final t = Translations.of(context).more.account;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);
    final decoration = cardSurfaceDecoration(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      color: colors.onSurfaceVariant,
    );

    final email = FirebaseSyncService.instance.currentUserEmail;
    final syncEnabled =
        FirebaseSyncService.instance.currentUserId != null &&
        appStateSettings[SettingKey.firebaseSyncEnabled] != '0';

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: decoration.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              builder: (_) => const EditProfileModal(),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 12,
              children: [
                UserAvatarDisplay(avatar: avatar, size: 52),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(
                        userName?.isNotEmpty == true
                            ? userName!
                            : t.fallback_name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        email ?? t.no_account,
                        style: secondary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Icon(
                              syncEnabled ? Icons.cloud_done : Icons.cloud_off,
                              size: 13,
                              color: syncEnabled
                                  ? appColors.success
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              syncEnabled ? t.sync_active : t.sync_inactive,
                              style: secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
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
