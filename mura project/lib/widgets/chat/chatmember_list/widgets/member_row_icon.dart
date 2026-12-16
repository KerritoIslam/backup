import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_image.dart';
import 'package:mura/widgets/text_display.dart';

class MemberRowIcon extends StatelessWidget {
  const MemberRowIcon({
    super.key,
    this.assetString,
    required this.height,
    this.onTap,
    this.descriptionUnder,
    this.isIcon = false
  });
  
  final String? assetString;
  final VoidCallback? onTap;
  final double height;
  final String? descriptionUnder;
  final bool isIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: descriptionUnder != null ? Dimensions.SLIM_NORMAL_MARGIN : Dimensions.THIN_MARGIN),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isIcon
            ? Container(
               margin: EdgeInsets.only(right: MediaQuery.of(context).size.width * .02),
               decoration: BoxDecoration(
                color: AppColors.stopAccent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white,
                  width: 2
                )
               ),
                height: height * 1.4,
                child: GestureDetector(
                  onTap: onTap,
                  child: Icon(Icons.close_sharp, color: AppColors.white, size: height * .95),
                )
              )
            : Padding(
              padding:  EdgeInsets.only(left: MediaQuery.of(context).size.width * .02),
              child: TappableImage(
                  assetPath: assetString ?? "",
                  height: height * 1.1,
                  onTap: onTap
                ),
            ),
          if (descriptionUnder != null)
            TextDisplay(text: descriptionUnder!, fontColor: FontColor.white,)
        ]
      )
    );
  }
}