import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/checklist/widgets/expansion_panel_widgets.dart';
import '../../miscellaneous/constants/dimensions.dart';
import '../../objects/checklist.dart';
import 'widgets/profile_checklist_items.dart';
import 'widgets/dash_checklist_items.dart';
import 'widgets/settings_checklist_items.dart';

class ChecklistDialog extends StatelessWidget {
    final Checklist checklistModel; // Replace YourRequiredType with the actual type of your required variable

  const ChecklistDialog({
    super.key,
    required this.checklistModel, // Add the required parameter here
  });

  @override
  Widget build(BuildContext context) {
    //ChecklistModel checklistModel = ChecklistModel.of(context);
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ChecklistExpansionPanelList(list: [
            ChecklistExpansionPanel(
                titleText: AppLanguage.profile,
                completed: checklistModel.checkProfile() == 0,
                fields: ProfileChecklistItems(checklistModel: checklistModel)),
            ChecklistExpansionPanel(
                titleText: AppLanguage.dash,
                completed: checklistModel.checkDash() == 0,
                fields: DashChecklistItems(checklistModel: checklistModel)),
            ChecklistExpansionPanel(
              titleText: AppLanguage.settings,
              completed: checklistModel.checkSettings() == 0,
              fields: SettingsChecklistItems(checklistModel: checklistModel),
            )
              ])
            )
          )
        ]
      )
    );
  }
}