import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/action_step_bubble_tag.dart';

class ActionStepsBubbles extends StatelessWidget {
  const ActionStepsBubbles({
    super.key,
    required this.actionSteps,
    required this.datetime,
    required this.markStepDone,
    required this.updateActionStep,
  });

  final List<ActionStep> actionSteps;
  final DateTime datetime;
  final Function(int, int) markStepDone;
  final Function(int, int, ActionStep) updateActionStep;

  @override
  Widget build(BuildContext context) {
    TrackModel trackModel = TrackModel.of(context);

    return Padding(
      padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
      child: ListView(
        shrinkWrap: true,
        children: _arrangeASInGroupOfThree.map((asBatch) => Padding(
          padding: EdgeInsets.only(bottom: Dimensions.SLIM_MARGIN),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (index) {
                  double bubbleWidth = MediaQuery.of(context).size.width * .30;
                if (index >= asBatch.length) return SizedBox(width: bubbleWidth);
                ActionStep actionStep = asBatch[index];
                  bool completed = actionStep.wasDoneOnXDay(datetime);
                  bool active = trackModel.calendarSelectedStepDate == datetime
                    && trackModel.selectedStep?.id == actionStep.id;
                  return GestureDetector(
                    child: ActionStepBubbleTag(
                      width: bubbleWidth,
                      completed: completed,
                      step: actionStep,
                      calendarView: true,
                      active: active,
                    ),
                    onDoubleTap: () => _markStepCompleted(context, actionSteps.indexWhere((eAS) => eAS.id == actionStep.id)),
                    onTap: () => _onSingleTap(context, active: active, trackModel: trackModel, itemIndex: actionSteps.indexWhere((eAS) => eAS.id == actionStep.id))
                  );
              }).toList(),
            )
          )
        ).toList(),
      )
    );
  }

  List<List<ActionStep>> get _arrangeASInGroupOfThree {
    List<List<ActionStep>> newAS = [];
    for (int i = 0; i < actionSteps.length; i+=3) {
      if (i + 3 <= actionSteps.length) {
        newAS.add(actionSteps.sublist(i, i + 3));
      } else if (i + 2 <= actionSteps.length) {
        newAS.add(actionSteps.sublist(i, i + 2));
      } else if (i < actionSteps.length) {
        newAS.add([actionSteps[i]]);
      }
    }
    return newAS;
  }

  void _markStepCompleted(BuildContext context, int index) async {
    if (datetime.isInCurrentWeek) {
      DateTime now = DateTime.now();
      if (datetime.isBefore(DateTime(now.year, now.month, now.day + 1))) {
        ActionStep tappedStep = actionSteps[index];
        await markStepDone(tappedStep.goalIndex!, tappedStep.stepIndex!);
        if (tappedStep.stepIndex != null && tappedStep.goalIndex != null) {
          int? goalIndex = tappedStep.goalIndex;
          if (goalIndex != null) updateActionStep(goalIndex, tappedStep.stepIndex!, tappedStep);      
        }
      } else {
        AppMethods.showToast(context, message: AppLanguage.cannotUpdateASofFuturedays);
      }
    } else {
      AppMethods.showToast(context, message: AppLanguage.cannotUpdateASofFutureorPreviousWeek);
    }
  }

  void _onSingleTap(BuildContext context, {required bool active, required TrackModel trackModel, required int itemIndex}) {
    // Action steps can only be selected to work on if they are in the current week and on the
    //  current day or earlier
    if (datetime.isInCurrentWeek) {
      DateTime now = DateTime.now();
      if (datetime.isBefore(DateTime(now.year, now.month, now.day + 1))) {
        if (active) {
          trackModel.calendarSelectedStepDate = null;
          trackModel.selectedStep = null;
        } else {
          trackModel.calendarSelectedStepDate = datetime;
          trackModel.selectedStep = actionSteps[itemIndex];
        }
      } else {
        AppMethods.showToast(context, message: AppLanguage.cannotUpdateASofFuturedays);
      }
    } else {
      AppMethods.showToast(context, message: AppLanguage.cannotUpdateASofFutureorPreviousWeek);
    }
  }
}