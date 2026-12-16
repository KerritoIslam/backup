import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';

extension BorderRadiusExtension on BorderRadius {
  static BorderRadius get thickBorderRadius => BorderRadius.circular(10);
}

extension OutlineInputBorderExtension on OutlineInputBorder {
  static get thickWhiteOutlineBorder => 
    OutlineInputBorder(
      borderRadius: BorderRadiusExtension.thickBorderRadius,
      borderSide: BorderSide(
        color: AppColors.thickWhiteBorder,
        width: AppConstants.thickWhiteBorderWidth
      ),
    );
}