import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class ToolbarButton extends StatelessWidget {
  const ToolbarButton({
    required this.icon,
    required this.toggleWith,
    required this.onPressed,
    required this.isDisabled,
    this.largeButton = false,
  super.key});

  final IconData icon;
  final bool toggleWith;
  final Function() onPressed;
  final bool isDisabled;
  final bool largeButton;


  @override
  Widget build(BuildContext context) {
    return RawMaterialButton(
      onPressed: isDisabled ?null : onPressed ,
      shape: CircleBorder(),
      elevation: 2.0,
      fillColor: !isDisabled ? toggleWith ? AppColors.mainAccent : AppColors.white : AppColors.disabledButton.withOpacity(0.5),
      padding: EdgeInsets.all(Dimensions.LARGE_MARGIN),
      child: Icon(
        icon,
        color: !isDisabled ? (toggleWith ? AppColors.white : AppColors.mainAccent) : AppColors.disabledButton,
        size: largeButton ? 40.0 : 20.0,
      ),
    );
  }
}