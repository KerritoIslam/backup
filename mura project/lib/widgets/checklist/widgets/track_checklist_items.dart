import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/checklist_model.dart';
import 'package:mura/widgets/checklist/widgets/expansion_panel_widgets.dart';
import '../../../miscellaneous/constants/dimensions.dart';

class TrackChecklistItems extends StatelessWidget {
  const TrackChecklistItems({super.key});

  @override
  Widget build(BuildContext context) {
    ChecklistModel checkListModel = ChecklistModel.of(context);
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChecklistItem(text: AppLanguage.shareYourLocation, completed: checkListModel.locationShared),
          ]
        )
      )
    );
  }
}