import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

enum VaudeoCallAvatarSize {small, normal, large}

class VaudeoCallAvatar extends StatelessWidget {
  const VaudeoCallAvatar({
    super.key,
    required this.networkImage,
    required this.widgetSize,
  });

  final String networkImage;
  final VaudeoCallAvatarSize widgetSize;

  @override
  Widget build(BuildContext context) {
    final double height = (widgetSize == VaudeoCallAvatarSize.small
                  ? Dimensions.VAUDEO_CALL_AVATAR_HEIGHT_SMALL 
                  : (widgetSize == VaudeoCallAvatarSize.normal 
                    ? Dimensions.VAUDEO_CALL_AVATAR_HEIGHT_NORMAL 
                    : Dimensions.VAUDEO_CALL_AVATAR_HEIGHT_LARGE));
    final double rounding = (widgetSize == VaudeoCallAvatarSize.small
                  ? Dimensions.CARD_ROUNDING*3
                  : Dimensions.CARD_ROUNDING*5);

    return Container(
      height: height,
      width: height,
      decoration: BoxDecoration(
        color: AppColors.thickWhiteBorder,
        border: Border.all(
          color: AppColors.thickWhiteBorder,
          width: AppConstants.vaudeoCallAvatarBorderWidth,
        ),
        borderRadius: BorderRadius.circular(rounding),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowDarker,
            offset: Offset(-5, 5.5),
            blurRadius: 4,
            spreadRadius: 0.0,
          ),
        ]
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(rounding*0.87),
        child: 
        networkImage.isEmpty 
        ? Image.asset(Assets.home_profile, fit: BoxFit.cover,)
        : Image.network(networkImage, fit: BoxFit.fitHeight,)
      ),
    );
  }
}