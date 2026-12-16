import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key, this.color = AppColors.mainAccent});
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Center(
        child: CircularProgressIndicator(
          color: color,
          strokeWidth: Dimensions.PROGRESS_INDICATOR_SIZE,
        )
    );
  }

}
