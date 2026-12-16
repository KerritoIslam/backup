import 'package:flutter/material.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/text_display.dart';

class PostAuthorName extends StatelessWidget {
  const PostAuthorName(
      {super.key, required this.userInfo, this.isBcast = false, this.onTap});

  final UserInfo userInfo;
  final bool isBcast;
  final Function(String name)? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap?.call(_userTitleName(userInfo)),
      child: TextDisplay(
          text: _userTitleName(userInfo),
          maxLines: 1,
          fontWeight: FontWeight.w600,
          fontSize: isBcast ? FontSize.large : FontSize.xlarge,
          overflow: TextOverflow.ellipsis),
    );
  }

  String _userTitleName(UserInfo userInfo) =>  userInfo.generateFullName(
              abbreviatedTitle: true,
              andTitle: true,
              andLastName: false,
              andMiddleInitial: false);
}
