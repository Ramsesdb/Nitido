import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';

/// Builds a widget with the name and the avatar of the user, and builds it
/// again when they change.
class UserProfileBuilder extends StatefulWidget {
  const UserProfileBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, String? userName, String? avatar)
  builder;

  @override
  State<UserProfileBuilder> createState() => _UserProfileBuilderState();
}

class _UserProfileBuilderState extends State<UserProfileBuilder> {
  final _profile = UserSettingService.instance.getUserProfile();

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _profile,
    initialData: (
      userName: appStateSettings[SettingKey.userName],
      avatar: appStateSettings[SettingKey.avatar],
    ),
    builder: (context, snapshot) =>
        widget.builder(context, snapshot.data!.userName, snapshot.data!.avatar),
  );
}
