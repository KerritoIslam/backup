import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class IntensitySelectors extends StatelessWidget {
  const IntensitySelectors({
    super.key,
    required this.onTapLowIntensityFilter,
    required this.lowIntensitySelected,
    required this.onTapMidIntensityFilter,
    required this.midIntensitySelected,
    required this.onTapHighIntensityFilter,
    required this.highIntensitySelected,
    required this.iconSize,
    this.actionStepView = false,
    this.iconPaddingReceived,
    this.disabled = false,
  });

  final VoidCallback onTapLowIntensityFilter;
  final bool lowIntensitySelected;
  final VoidCallback onTapMidIntensityFilter;
  final bool midIntensitySelected;
  final VoidCallback onTapHighIntensityFilter;
  final bool highIntensitySelected;
  final double iconSize;
  final bool actionStepView;
  final EdgeInsets? iconPaddingReceived;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    EdgeInsets iconPadding = iconPaddingReceived ?? EdgeInsets.all(Dimensions.SLIM_MARGIN);
    Color selectedColor = AppColors.white;
    return Opacity(
      opacity : disabled ? AppConstants.disabledOpacity : 1,
      child: Container(
        decoration: actionStepView ? BoxDecoration(
          border: Border.all(
            color: AppColors.thickWhiteBorder,
            width: AppConstants.thickWhiteBorderWidth,
          ),
          borderRadius: BorderRadiusExtension.thickBorderRadius
        ) : null,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                    onTap: disabled ? () {} : onTapLowIntensityFilter,
                child: Container(
                  padding: iconPadding,
                  color: lowIntensitySelected ? selectedColor : null,
                  child: Image.asset(Assets.low_Intensity, height: iconSize,)
                )
              )
            ),
            Expanded(
              child: GestureDetector(
                    onTap: disabled ? () {} : onTapMidIntensityFilter,
                child: Container(
                  padding: iconPadding,
                  color: midIntensitySelected ? selectedColor : null,
                  child: Image.asset(Assets.mid_intensity, height: iconSize,)
                )
              )
            ),
            Expanded(
              child: GestureDetector(
                    onTap: disabled ? () {} : onTapHighIntensityFilter,
                child: Container(
                  padding: iconPadding,
                  color: highIntensitySelected ? selectedColor : null,
                  child: Image.asset(Assets.high_intensity, height: iconSize,)
                )
              )
            )
          ]
        )
      ),
    );
  }
}