import 'package:flutter/material.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/village/widgets/village_post_input/widgets/bna/widgets/date_time_buttons.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/time_chooser.dart';

class DateTimeDisplay extends StatelessWidget {
  const DateTimeDisplay({
    super.key,
    required this.imageSize,
    required this.dateOrTime,
    required this.onDateOrTimeSelected
  });

  final double imageSize;
  final DateOrTime dateOrTime;
  final Function(dynamic) onDateOrTimeSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * Dimensions.PU_TEXTBOX_INPUT_HEIGHT_FACTOR,
      width: imageSize,
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.thickWhiteBorder,
          width: AppConstants.thickWhiteBorderWidth
        ),
        borderRadius: BorderRadiusExtension.thickBorderRadius
      ),
      child: Align(
        alignment: Alignment.center,
        child: dateOrTime == DateOrTime.date
          ? DateChooser(
            yearsBefore: 80,
            lastAvailableDate: TimeStamp.now(),
            onSelected: (DateTime dt) => onDateOrTimeSelected(dt),
          )
          : TimeChooser(
            onSelected: (TimeOfDay tod) => onDateOrTimeSelected(tod),
          )
      )
    );
  }
}