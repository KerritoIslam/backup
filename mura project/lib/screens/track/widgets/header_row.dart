

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/popups/hold_down_info_popup.dart';
import 'package:mura/widgets/text_display.dart';

import '../../../miscellaneous/constants/app_language.dart';

class TrackLogo extends StatelessWidget {
  const TrackLogo({super.key, required this.onTap, required this.previousPage});

  final VoidCallback onTap;
  final String previousPage;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: HoldDownInfoPU(
          logoTitle: AppLanguage.muraChatTitle,
          explanation: AppLanguage.muraChatTitle,
          child: Image.asset(Assets.muralogo_transparent, height: kToolbarHeight * 0.87)),
    );
  }
}

class TrackTitleText extends StatelessWidget {
  const TrackTitleText({super.key, required this.screenWidth, required this.title, required this.previousPage});

  final double screenWidth;
  final String title;
  final String previousPage;

  @override

  Widget build(BuildContext context) {

    const double logoWidth = 113;
    final double trackTitleOffsetLeft = (Dimensions.NORMAL_MARGIN * 2) + logoWidth;
    final double trackTitleWidth = ((Dimensions.NORMAL_MARGIN * 3) + logoWidth);
    
    return Positioned(
      top: AppConstants.seshProgram.contains(previousPage) ? 0 : kToolbarHeight,
      height: kToolbarHeight * 1.5,
      left: trackTitleOffsetLeft,
      child: SizedBox(
        height: kToolbarHeight * 1.5,
        width: screenWidth - trackTitleWidth,
        child: Center(
          child: TextDisplay(
            text: title,
            fontWeight: FontWeight.w800,
            fontSize: FontSize.xlarge,
            overflow: TextOverflow.ellipsis
          )
        )
      )
    );
  }
}