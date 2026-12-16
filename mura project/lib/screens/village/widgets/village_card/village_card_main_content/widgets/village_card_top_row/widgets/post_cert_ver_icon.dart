import 'package:flutter/material.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/verified_certified_icon.dart';

class PostCertVerIcon extends StatelessWidget {
  const PostCertVerIcon({super.key, required this.userInfo, this.isBcast = false,this.iconSize});

  final UserInfo userInfo;
  final bool isBcast;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    double size = iconSize ?? (isBcast ? 22 : 25);
    return Padding(
      padding: const EdgeInsets.only(top: 2.5, left: 5),
      child: VerifiedCertifiedIcon(userInfo: userInfo, iconSize: size,)
    );
  }
}