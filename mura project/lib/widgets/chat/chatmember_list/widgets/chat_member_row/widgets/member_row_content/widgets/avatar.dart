import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/avatar.dart';

class ChatMemberRowAvatar extends StatelessWidget {
  const ChatMemberRowAvatar({super.key, required this.member});

  final UserInfo member;

  @override
  Widget build(BuildContext context) {
    return Avatar(
      height: 48,
      width: 42,
      sourceUrl: member.avatar,
      status: member.status,
      onTap: () => Navigation.openProfile(context, userId: member.userId),
    );
  }
}
