import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/checklist/widgets/expansion_panel_widgets.dart';
import 'package:mura/widgets/space.dart';
import '../../../miscellaneous/constants/dimensions.dart';
import '../../../objects/checklist.dart';

class ProfileChecklistItems extends StatelessWidget {
  final Checklist checklistModel; // Replace YourRequiredType with the actual type of your required variable
  const ProfileChecklistItems({super.key, required this.checklistModel,});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChecklistItem(text: AppLanguage.addOneGoal, completed: checklistModel.goal ?? false),
            Space(),
            ChecklistItem(text: AppLanguage.inviteOneMotivator, completed: checklistModel.motivator ?? false),
            Space(),
            ChecklistItem(text: AppLanguage.takeASelfie, completed: checklistModel.selfie ?? false),
          ]
        )
      )
    );
  }
}