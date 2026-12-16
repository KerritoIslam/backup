import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'widgets/certifications/certifications.dart';

class SubSection1 extends StatefulWidget {
  SubSection1(
      {Key? key, required this.shownCertPu, required this.onChangeShowCertPu})
      : super(key: key);

  bool shownCertPu;
  VoidCallback onChangeShowCertPu;

  @override
  State<SubSection1> createState() => _SubSection1State();
}

class _SubSection1State extends State<SubSection1> {
  late SignupModel signupModel;
  FontColor textColor = FontColor.primary;
  Color borderColor = AppColors.white;
  Color buttonColor = AppColors.white;
  bool isCertInboxEnabled = true;
  bool isFocus = false;
  bool isEnabled = false;
  @override
  void initState() {
    super.initState();
    // Initialize with enabled state
    textColor = FontColor.white;
    borderColor = AppColors.mainAccent;
    buttonColor = AppColors.mainAccent;
    isCertInboxEnabled = false;
    // Enable user to advance sign up by default
    WidgetsBinding.instance.addPostFrameCallback((_) {
      signupModel.canAdvance = true;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    signupModel = SignupModel.of(context);
    // Ensure canAdvance is true when widget is built
    signupModel.canAdvance = true;
  }

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    if (signupModel.mainInputFlex != SignupFlex.large) {
      signupModel.mainInputFlex = SignupFlex.large;
    }
    return Column(children: [
      Certifications(
          shownCertPu: widget.shownCertPu,
          onChangeShownCertPu: widget.onChangeShowCertPu,
          isCertInboxEnabled: isCertInboxEnabled,
          isFocus: isFocus,
          onChangeIsFocus: () => setState(() => isFocus = true)),
      _noneYetButton
    ]);
  }

  Widget get _noneYetButton {
    return InkWell(
      onTap: () {
        setState(() {
          isEnabled = !isEnabled;
          textColor = textColor == FontColor.primary
              ? FontColor.white
              : FontColor.primary;
          borderColor = borderColor == AppColors.white
              ? AppColors.mainAccent
              : AppColors.white;
          buttonColor = buttonColor == AppColors.white
              ? AppColors.mainAccent
              : AppColors.white;
          isCertInboxEnabled = !isCertInboxEnabled;
          signupModel.canAdvance = true;
          isFocus = false;
        });
      },
      child: Container(
          height: 34,
          child: Center(
              child:
                  TextDisplay(text: AppLanguage.noneYet, fontColor: textColor)),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
            color: buttonColor,
          )),
    );
  }
}
