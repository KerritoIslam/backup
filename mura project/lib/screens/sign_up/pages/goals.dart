import 'package:flutter/material.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/goal_suggestion.dart';
import 'package:mura/screens/sign_up/widgets/goal_suggestions.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/goal/goal_list.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/widgets/signup_template.dart';
import 'package:mura/widgets/space.dart';

class SignupGoals extends StatefulWidget{
  const SignupGoals({Key? key}) : super(key: key);

  @override
  _SignupGoalsState createState() => _SignupGoalsState();
}

class _SignupGoalsState extends State<SignupGoals>{
  late SignupModel signupModel;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);

    return SignupTemplate(
      showTitle: false,
      title: AppLanguage.startingGoal,
      content: [
        TextDisplay(
          text: AppLanguage.setYourGoalsInstructions,
          textAlign: TextAlign.center,
          fontWeight: FontWeight.w600,
        ),
        Space(),
        Expanded(
          flex: 2,
          child: GoalList(
            goals: signupModel.goals,
            upsert: (int index, Goal goal, bool isEdit){
              signupModel.updateGoal(index, goal: goal);
            },
          )
        ),
        if (showSuggestions)
          TextDisplay(
            text: AppLanguage.suggestedGoals,
            fontWeight: FontWeight.bold,
            fontSize: FontSize.large,
            textAlign: TextAlign.center,
          ),
        if (showSuggestions)
          Expanded(
            child: GoalSuggestions(
              suggestedGoals: signupModel.goalSuggestions,
              onTap: _onTap,
            )
          )
        ],
    );
  }

  void _onTap(GoalSuggestion goalSuggestion, int index) {
    if (signupModel.goals.length < 3) {
      final goal = goalSuggestion.goal;
      if(goalSuggestion.message.isNotBlank) AppDialog.messageDialog(context, message: goalSuggestion.message, buttonText: AppLanguage.gotIt);
      signupModel.addGoal(goal);
      signupModel.updateGoalSuggestion(index);
    } else {
      AppDialog.messageDialog(context, message: AppLanguage.alreadyHaveThreeGoals, buttonText: AppLanguage.ok);
    }
  }

  bool get showSuggestions => signupModel.goalSuggestions.isNotEmpty && signupModel.goals.length < 3;

}