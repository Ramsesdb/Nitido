import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/presentation/widgets/user_avatar.dart';

class UserAvatarDisplay extends StatefulWidget {
  const UserAvatarDisplay({
    super.key,
    this.avatar,
    this.size = 36,
    this.border,
    this.backgroundColor,
  });

  final String? avatar;
  final Border? border;
  final double size;
  final Color? backgroundColor;

  @override
  State<UserAvatarDisplay> createState() => _UserAvatarDisplayState();
}

class _UserAvatarDisplayState extends State<UserAvatarDisplay> {
  /// The photo uploaded by the user, if any. It has priority over the avatar.
  final _photo = AttachmentsService.instance
      .watchFirstByOwner(
        ownerType: AttachmentOwnerType.userProfile,
        ownerId: 'current',
        role: 'avatar',
      )
      .asyncMap((attachment) async {
        if (attachment == null) return null;

        final file = await AttachmentsService.instance.resolveFile(attachment);
        return file.existsSync() ? file : null;
      });

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _photo,
    builder: (context, snapshot) {
      final file = snapshot.data;

      return file == null
          ? UserAvatar(
              avatar: widget.avatar,
              size: widget.size,
              border: widget.border,
              backgroundColor: widget.backgroundColor,
            )
          : _ImageAvatar(
              file: file,
              size: widget.size,
              border: widget.border,
              backgroundColor: widget.backgroundColor,
            );
    },
  );
}

class _ImageAvatar extends StatelessWidget {
  const _ImageAvatar({
    required this.file,
    required this.size,
    this.border,
    this.backgroundColor,
  });

  final File file;
  final Border? border;
  final double size;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      clipBehavior: Clip.hardEdge,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: backgroundColor ?? colorScheme.primaryContainer,
        border: border,
      ),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: backgroundColor ?? colorScheme.primaryContainer,
        ),
        child: Image.file(
          file,
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) {
            return UserAvatar(
              avatar: null,
              size: size,
              border: border,
              backgroundColor: backgroundColor,
            );
          },
        ),
      ),
    );
  }
}
