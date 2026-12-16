import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/assets.dart';

class MenWomenSelector extends StatelessWidget {
  const MenWomenSelector({
    super.key,
    required this.onTapWomenFilter,
    required this.womenSelected,
    required this.onTapMenFilter,
    required this.menSelected,
    required this.iconSize,
    this.isProgramOrSeshDialog = false,
  });

  final VoidCallback onTapWomenFilter;
  final bool womenSelected;
  final VoidCallback onTapMenFilter;
  final bool menSelected;
  final double iconSize;
  final bool isProgramOrSeshDialog;
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onTapMenFilter,
            child: Container(
              height: isProgramOrSeshDialog ? double.infinity : null,
              padding:  isProgramOrSeshDialog ? EdgeInsets.only(top: Dimensions.SLIM_MARGIN) : null,
              alignment:  isProgramOrSeshDialog ? Alignment.center : null,
              color: menSelected ? AppColors.thickWhiteBorder : null,
              child: Image.asset(Assets.fellas, height: iconSize*1.5,)
            )
          )
        ),
        Expanded(
          child: GestureDetector(
            onTap: onTapWomenFilter,
            child: Container(
              height: isProgramOrSeshDialog ? double.infinity : null,
              padding:  isProgramOrSeshDialog ? EdgeInsets.only(top: Dimensions.SLIM_MARGIN) : null,
              alignment:  isProgramOrSeshDialog ? Alignment.center : null,
              color: womenSelected ?AppColors.thickWhiteBorder : null,
              child: Image.asset(Assets.ladies, height: iconSize*1.5,)
            )
          )
        ),
      ]
    );
  }
}