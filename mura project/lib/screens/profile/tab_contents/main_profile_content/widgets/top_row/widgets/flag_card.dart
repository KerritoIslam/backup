import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class FlagCard extends StatelessWidget {
  final double cardSize;
  final VoidCallback onTap;

  const FlagCard({
    super.key,
    required this.cardSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardSize,
        height: cardSize,
        decoration: BoxDecoration(
          color: AppColors.lightRed,
          borderRadius: BorderRadius.circular(Dimensions.HUGE_ROUNDING),
          border: Border.all(
              color: AppColors.redAccent, width: Dimensions.SMALLER_SPACE),
        ),
        child: Center(
          child: Icon(
            Icons.flag_outlined,
            color: Colors.white,
            size: cardSize * 0.6,
          ),
        ),
      ),
    );
  }
}
