import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/text_display.dart';

import '../../../../../miscellaneous/constants/dimensions.dart';

class NameRow extends StatelessWidget {
  const NameRow({super.key, required this.userType, required this.userInfo})
     ;

  final UserType? userType;
  final UserInfo userInfo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(width: Dimensions.SMALL_SPACE),
        userInfo.isVerified
            ? Container(
                width: Dimensions.NORMAL_SPACE_PLUS,
                height: Dimensions.NORMAL_SPACE_PLUS,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(
                      Assets.getVerifiedIcon(userType!),
                    ),
                  ),
                ),
              )
            : SizedBox.shrink(),
        SizedBox(width: Dimensions.XSMALL_SPACE),
        TextDisplay(
          text: _name,
          textAlign: TextAlign.center,
          fontWeight: FontWeight.w800,
        ),
      ],
    );
  }

  String get _name {
    return userType == UserType.expert || userType == UserType.trainer
        ? userInfo.generateFullName(
            andTitle: true, andLastName: false, andMiddleInitial: false)
        : userInfo.firstName;
  }
}
