import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/header.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/sub_type_buttons.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

class SubSection1 extends StatefulWidget {
  SubSection1({Key? key, }) : super(key: key);

  @override
  State<SubSection1> createState() => _SubSection1State();
}

class _SubSection1State extends State<SubSection1> {
  late SignupModel signupModel;
  bool showedEstablishedPopup = false;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    signupModel.mainInputFlex = SignupFlex.medLarge;
    return Column(
      children: [
        Header(text: AppLanguage.type, topPadding: false),
        SubTypeButtons(),
        Header(text: AppLanguage.numberLocations),
        _numLocations,
        Header(text: AppLanguage.establishedOn),
        _establishedOn
      ]
    );
  }

  Widget get _numLocations {
    return SignupInput(
      hintText: AppLanguage.numberLocations,
      initText: signupModel.numLocations,
      keyboardType: TextInputType.number,
      onChanged: (value) => signupModel.numLocations = value,
      validation: (String value) => signupModel.validateNumLocation(value)
    );
  }

  Widget get _establishedOn {
    return InputDateChooser(
        initialValue: signupModel.established,
        promptText: AppLanguage.establishedOn,
        yearsAfter: 0,
        yearsBefore: 30,
        onSelected: (value) => signupModel.established = value,
        initialTapAction: () {
          if (!showedEstablishedPopup) {
            AppDialog.messageDialog(context, message: AppLanguage.establishedOnPopUpText);
            setState(() => showedEstablishedPopup = true);
          }
        }
    );
  }
}