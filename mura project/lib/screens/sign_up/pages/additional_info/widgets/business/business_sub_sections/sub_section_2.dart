import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/leader.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/header.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/leader/leader_dialog_content.dart';
import 'package:mura/widgets/leader/leader_view.dart';
import 'package:mura/widgets/space.dart';

class SubSection2 extends StatefulWidget {
  SubSection2({Key? key, }) : super(key: key);

  @override
  State<SubSection2> createState() => _SubSection2State();
}

class _SubSection2State extends State<SubSection2> {
  late SignupModel signupModel;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    signupModel.mainInputFlex = SignupFlex.medium;
    signupModel.topLogoFlex = SignupFlex.small;

    return Column(
      children: [
        _headerRow,
        LeaderList(signupModel: signupModel)
      ]
    );
  }

  Widget get _headerRow {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Header(text: AppLanguage.leadership),
        Space(),
        Padding(
          padding: EdgeInsets.only(top: Dimensions.NORMAL_SPACE),
          child: GestureDetector(
            onTap: () => AppDialog.titledDialog(
              context,
              height: DialogPopUpHeight.halfPlus,
              title: AppLanguage.addLeader,
              content: LeaderDialogContent(
                onDone: (Leader leader){
                  signupModel.addLeader(leader);
                }
              ),
            ),
            child: Image.asset(Assets.add, width: Dimensions.SMALL_BUTTON_DIAM, height: Dimensions.SMALL_BUTTON_DIAM),
          )
        ),
      ]
    );
  }
}