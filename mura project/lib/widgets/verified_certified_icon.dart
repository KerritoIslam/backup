import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/user_info.dart';

class VerifiedCertifiedIcon extends StatelessWidget {
  const VerifiedCertifiedIcon({
    super.key,
    required this.userInfo,
    required this.iconSize,
    this.whiteVersion = false
  });

  final UserInfo? userInfo;
  final double iconSize;
  final bool whiteVersion;

  @override
  Widget build(BuildContext context) {
    return _imagePath.isNotEmpty 
     ? Image.asset(
       _imagePath,
       height: iconSize,
       color: whiteVersion ? AppColors.white : null
     ) 
     : Container();
  }

  String get _imagePath {
    // if (userInfo.isCertified) {
    //   switch (userInfo.userType) {
    //     case AppConstants.business:
    //       return Assets.certified_business;
    //     case AppConstants.trainer:
    //       return Assets.certified_trainer;
    //     case AppConstants.expert:
    //       return Assets.certified_expert;
    //   }
    // }
    if (userInfo?.isVerified ?? false) {
      switch (userInfo?.userType) {
        case AppConstants.business:
          return whiteVersion ? Assets.verified_business_white : Assets.verified_business;
        case AppConstants.trainer:
          return whiteVersion ? Assets.verified_trainer_white : Assets.verified_trainer;
        case AppConstants.expert:
          return whiteVersion ? Assets.verified_expert_white : Assets.verified_expert;
      }
    }
    return "";
  }
}