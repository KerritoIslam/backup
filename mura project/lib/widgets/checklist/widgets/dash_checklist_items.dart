import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/checklist/widgets/expansion_panel_widgets.dart';
import 'package:mura/widgets/space.dart';
import '../../../miscellaneous/constants/dimensions.dart';
import '../../../objects/checklist.dart';

class DashChecklistItems extends StatelessWidget {
  final Checklist checklistModel;
  const DashChecklistItems({super.key, required this.checklistModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          ChecklistItem(
              text: AppLanguage.createYourPhilosophy,
              completed: checklistModel.philosophy ?? false),
            Space(),
          ChecklistItem(
              text: AppLanguage.uploadYourIntroVideo, completed: checklistModel.video ?? false),
            Space(),
          ChecklistItem(
              text: AppLanguage.createAtLeastOneProgram,
              completed: checklistModel.program ?? false),

          ]
        )
      )
    );
  }
}