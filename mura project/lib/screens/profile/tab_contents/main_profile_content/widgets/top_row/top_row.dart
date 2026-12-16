import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';

import 'widgets/motivators_believers.dart';

class TopRow extends StatelessWidget {
   const TopRow({
    super.key,
    required this.avatar,
    required this.profileBelongsToUser,
    required this.uploadAvatar,
    required this.userType,
    required this.userInfo,
  });

  final String avatar;
  final bool profileBelongsToUser;
  final Function(File?) uploadAvatar;
  final UserType? userType;
  final UserInfo userInfo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
            topRight: Radius.circular(Dimensions.CARD_ROUNDING + Dimensions.THICK_BORDER_WIDTH),
            bottomRight: Radius.circular(Dimensions.CARD_ROUNDING + Dimensions.THICK_BORDER_WIDTH)
            ),
            color: AppColors.thickWhiteBorder
          ),
          alignment: Alignment.bottomLeft,
          height: Dimensions.AVATAR_HEIGHT,
          width: Dimensions.AVATAR_HEIGHT + Dimensions.NORMAL_SPACE,
          padding: EdgeInsets.all(Dimensions.THICK_BORDER_WIDTH).copyWith(left: 0),
          child: Avatar(
            sourceUrl: avatar,
            height: Dimensions.AVATAR_HEIGHT,
            width: Dimensions.AVATAR_HEIGHT + Dimensions.NORMAL_SPACE,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(Dimensions.CARD_ROUNDING),
              bottomRight: Radius.circular(Dimensions.CARD_ROUNDING),
            ),
            onTap: () => _onAvatarTap(context),
          )
        ),
        if(userType == UserType.business) ...[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MotivatorsBelievers(isbelieversInfo: true, userInfo: userInfo, profileBelongsToUser: profileBelongsToUser),
              ],
            ),
          ),
          Space(),
        ] else ...[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MotivatorsBelievers(isbelieversInfo: false, userInfo: userInfo, profileBelongsToUser: profileBelongsToUser),
              ],
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MotivatorsBelievers(isbelieversInfo: true, userInfo: userInfo, profileBelongsToUser: profileBelongsToUser),
              ],
            ),
          ),
          Space(spacing: Spacing.xsmall),
        ],
      ],
    );
  }

  void _onAvatarTap (BuildContext context) {
    if (profileBelongsToUser) {
      AppDialog.titledDialog(
        context,
        title: AppLanguage.editProfilePic,
        content: AppDialog.takePhotoVideoOrSelectImageDialogContent(
          context,
          showExit: false,
          onTapTakePhoto: () async =>
            await AppMethods.takeImage().then((File? value) {
            File? imageFile = value;
            uploadAvatar(imageFile);
            Navigator.of(context).pop();
          }),
          onTapFromCameraRoll: () async =>
            await AppMethods.importGalleryImage().then(
            (File? value) {
              File? imageFile = value;
              uploadAvatar(imageFile);
              Navigator.of(context).pop();
            },
          ),
        ),
      );       
    }
  }
}
