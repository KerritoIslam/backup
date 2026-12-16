import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/goal/goal_list.dart';
import 'package:mura/widgets/text_display.dart';

class GoalsPanel extends StatelessWidget {
  const GoalsPanel({
    super.key, 
    required this.program, 
    required this.onGoalUpsert, 
    required this.onGoalTitleChange,
    required this.selectableDays,
    this.showPersonalProgramGoalMessage = false,
  });

  final Program program;
  final Function(Goal) onGoalUpsert;
  final Function(String) onGoalTitleChange;
  final List<int> selectableDays;
  final bool showPersonalProgramGoalMessage;

  @override
  Widget build(BuildContext context) {
    return showPersonalProgramGoalMessage
      ? TextDisplay(text: AppLanguage.addClientsGoalAfterDiscussion, fontColor: FontColor.darkest)
      : SizedBox(
          height: MediaQuery.of(context).size.height * .3,
          child: GoalList(
            goals: [program.goal!],
            editTitleOnly: true,
            upsert: (int index, Goal goal, bool isEdit) => onGoalUpsert(goal),
            onGoalTitleChange: onGoalTitleChange,
            selectableDays: selectableDays,
            programView: true,
            program: program,
          )
        );
  }
}