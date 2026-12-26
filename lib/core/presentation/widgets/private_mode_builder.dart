import 'package:flutter/widgets.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';

/// Tells whether the private mode is on, for what can not be blurred, like the
/// tooltips that a chart paints.
class PrivateModeBuilder extends StatelessWidget {
  const PrivateModeBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, bool isInPrivateMode) builder;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: PrivateModeService.instance.privateModeStream,
    initialData: PrivateModeService.instance.isPrivate,
    builder: (context, snapshot) => builder(context, snapshot.data ?? false),
  );
}
