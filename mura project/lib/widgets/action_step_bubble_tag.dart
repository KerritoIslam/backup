import 'package:flutter/cupertino.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/bubble_tag.dart';

class ActionStepBubbleTag extends StatelessWidget {
  const ActionStepBubbleTag({
    super.key,
    this.width,
    required this.completed,
    required this.step,
    required this.calendarView,
    this.active = false,
    this.isTracking = false,
  });

  final double? width;
  final bool completed;
  final ActionStep step;
  final bool calendarView;
  final bool active;
  final bool isTracking;

  @override
  Widget build(BuildContext context) {
    double bubbleHeight = MediaQuery.of(context).size.height * (calendarView ? .055 : .065);
    return BubbleTag(
      horizontalPadding: Dimensions.THIN_MARGIN,
      verticalPadding: Dimensions.THIN_MARGIN,
      height: bubbleHeight,
      width: width,
      fillFullWidth: true,
      color: completed ? AppColors.completedActionStep : 
        calendarView || active ? AppColors.white : AppColors.transparent,
      stringWidget: step.displayStringWidget(textColor: AppColors.darkBlue.withOpacity(isTracking && !active ? AppConstants.disabledOpacity : 1)),
      useWrap: false,
      dropShadowColor: calendarView ? completed ? null : AppColors.bubbleTagDropShadow : null,
      border: !completed && (active || !calendarView) ? 
        Border.all(
              color: active
                  ? AppColors.darkBlue
                  : completed
                      ? AppColors.transparent
                      : AppColors.white.withOpacity(isTracking ? AppConstants.disabledOpacity : 1),
          width: AppConstants.thickWhiteBorderWidth,
        ) : null,
    );
  }
}