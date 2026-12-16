import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/widgets/checklist/widgets/expansion_panel_widgets.dart';
import 'package:mura/widgets/space.dart';
import '../../../miscellaneous/constants/dimensions.dart';
import '../../../screens/profile/verify_id.dart';

class SettingsChecklistItems extends StatelessWidget {
  final Checklist checklistModel;
  const SettingsChecklistItems({super.key, required this.checklistModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
        child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      VerifyID(), // Replace NewScreen with the screen you want to navigate to
                ),
              );
            },
            child: ChecklistItem(
              text: AppLanguage.verifyYourIdentity,
              completed: checklistModel.verifyID ?? false,
            ),
          ),
          Space(),
          if (checklistModel.noCert == false)
          ChecklistItem(
                text: AppLanguage.proofOfCertLicense, completed: checklistModel.proofCert ?? false),
          if (checklistModel.noCert == false)
          Space(),
          if (checklistModel.noDegree == false)
            ChecklistItem(
                text: AppLanguage.proofOfDegree, completed: checklistModel.proofDegree ?? false),
          if (checklistModel.noDegree == false)
          Space(),
          ChecklistItem(text: AppLanguage.createPurse, completed: checklistModel.purse ?? false),
        ])));
  }
}
