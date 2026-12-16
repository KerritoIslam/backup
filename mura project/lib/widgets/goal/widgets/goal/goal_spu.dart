import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/goal/widgets/goal/upsert_goal_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';

void goalAddEditSlidingPopUp(
  context, {
    required String title,
    Goal? goal, 
    required Function(Goal)? upsert,
  Function(Goal)? onDelete,
  bool disabled = false,
  }) =>   
    SlidingPopUp.slidingPopUpBottom(
        context,
        title: title,
        height: goal == null ? SlidingPopUpHeight.mediumPlus : SlidingPopUpHeight.small,
        child: UpsertGoalDialogContent(
          goal: goal,
          onUpsert: (Goal goal) => upsert?.call(goal),
          onDelete: onDelete,
        disabled: disabled,
        ),
      );