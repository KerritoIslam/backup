import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/widgets/text_display.dart';

class BorderLabelledBox extends StatelessWidget {
  const BorderLabelledBox({
      super.key,
      required this.child,
      required this.title,
      this.width,
      this.height,
      this.noPadding = false,
      this.horizontalPadding,
      this.verticalPadding,
      this.opacity = 1.0,
    });

  final double? width;
  final double? height;
  final Widget child;
  final String title;
  final bool noPadding;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
        children: [
          Container(
            height: height,
            margin: EdgeInsets.only(top: Dimensions.XLARGE_MARGIN),
            padding: noPadding? null : EdgeInsets.only(
                  left: horizontalPadding ?? Dimensions.NORMAL_MARGIN, 
                  right: horizontalPadding ?? Dimensions.NORMAL_MARGIN, 
                  top: verticalPadding ?? Dimensions.XLARGE_MARGIN,
                  bottom: verticalPadding ?? Dimensions.SLIM_MARGIN,
                ),
              width: width,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.thickWhiteBorder,
                  width: AppConstants.thickWhiteBorderWidth,
                ),
                borderRadius: BorderRadiusExtension.thickBorderRadius
              ),
            child: Opacity(
              opacity: opacity,
              child: child
            )
          ),
          Positioned(
            top: 0,
            left: 5,
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadiusExtension.thickBorderRadius),
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN, horizontal: Dimensions.NORMAL_MARGIN),
                child: TextDisplay(
                  text: title, 
                  fontSize: FontSize.large, 
                  fontColor: FontColor.darkest,
                  fontWeight: FontWeight.bold
                  ),
              ),
            )
          )
        ],
    );
  }
}