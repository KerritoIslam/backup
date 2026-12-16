import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/goal_suggestion.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class GoalSuggestions extends StatelessWidget {
  GoalSuggestions({Key? key, required this.suggestedGoals, this.onTap}) : super(key: key);

  List<GoalSuggestion> suggestedGoals;
  void Function(GoalSuggestion, int)? onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: suggestedGoals.length,
        itemBuilder: (context, index){
          final suggestedGoal = suggestedGoals[index];
          return _goalCard(
              suggestedGoal.goal,
              onTap: onTap != null ? () => onTap!(suggestedGoal, index) : () {}
          );
        }
    );
  }
  _goalCard(Goal goal, {required Function() onTap}){
    return InkWell(
        splashColor: AppColors.inkSplash,
        onTap: onTap,
        child: Container(
          height: 30,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
              color: AppColors.secondaryAccent,
              borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  offset: const Offset(0, 5),
                  blurRadius: 3.0,
                )
              ]
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Space(spacing: Spacing.small,),
              const Icon(
                Icons.add,
                color: AppColors.buttonText
                ),
              Space(spacing: Spacing.small,),
              Expanded(child: TextDisplay(
                  text: goal.title ?? "",
                  fontWeight: FontWeight.bold,
                  fontSize: FontSize.header
              ),
              ),
            ],
          ),
        )
    );
  }
}