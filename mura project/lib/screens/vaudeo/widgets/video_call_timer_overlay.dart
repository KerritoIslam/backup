import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class TimerOverlay extends StatelessWidget {
  const TimerOverlay({
    super.key,
    required String timerString,
  }) : _timerString = timerString;

  final String _timerString;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.transparent,
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: Container(height: 2,color: AppColors.white,)
          ),
          Card(
            margin: EdgeInsets.zero,
            color: AppColors.white,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_NORMAL_MARGIN),
              child: TextDisplay(
                text: _timerString,
                fontSize: FontSize.xlarge,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Container(height: 2,color: AppColors.white,)
          )
        ],
      ),
    );
  }
}