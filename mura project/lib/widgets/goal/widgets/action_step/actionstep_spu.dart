

import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/goal/widgets/action_step/actionstep_dialog_content.dart';

void actionStepAddEditPopUp(
  context, {
    required String title,
    ActionStep? actionStep,
    required bool programView,
    required Goal goal,
    int? index,
    List<int>? selectableDays,
    Function(Goal)? upsert,
    Program? program,
    bool newStep = false
  }) =>
    AppDialog.titledDialog(
      context,
      title: title,
      height: DialogPopUpHeight.halfPlus,
      content: ActionStepDialogContent(
        step: actionStep,
        goal: goal,
        programView: programView,
        onDone: (ActionStep step) {
          Goal tempGoal = goal;
          if (actionStep == null || newStep) {
            tempGoal.addActionStep(step);
          } else if (index != null) {
            tempGoal.updateActionStep(index, step);
          }
          upsert?.call(tempGoal);
        },
        selectableDays: selectableDays,
        onDelete: actionStep == null 
          ? null 
          : (ActionStep step) {
            AppDialog.yesNoDialog(context,
              message: AppLanguage.deleteActionStepWarning,
              onYesClick: () {
                Goal tempGoal = goal;
                tempGoal.deleteActionStep(step);
                upsert?.call(tempGoal);
                Navigator.pop(context);
              }
            );
          },
        program: program
      ),
    );