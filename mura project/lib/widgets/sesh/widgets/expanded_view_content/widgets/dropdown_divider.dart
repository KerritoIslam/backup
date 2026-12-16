import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class DropDownDivider extends StatelessWidget {
  const DropDownDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN, horizontal: Dimensions.NORMAL_MARGIN),
      color: AppColors.white,
      width: Dimensions.THIN_MARGIN,
    );
  }
}