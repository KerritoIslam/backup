import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/leader.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/business/business_only_fields.dart';
import 'package:mura/screens/sign_up/widgets/signup_template.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/bubble_arrows_page_navigation.dart';
import 'package:mura/models/signup_model.dart';
import 'widgets/expert_trainer/non_business_fields.dart';

class AdditionalInfo extends StatefulWidget {
  const AdditionalInfo({super.key, required this.isKeyboardOpen});
  final bool isKeyboardOpen;
  @override
  State<AdditionalInfo> createState() => _AdditionalInfoState();
}

class _AdditionalInfoState extends State<AdditionalInfo> {
  double inputHeight = Dimensions.SIGNUP_INPUT_HEIGHT_SMALL;
  late List<Leader> leaders;
  late SignupModel signupModel;
  late bool isTrainer;
  double arrowSize = 35;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    isTrainer = signupModel.accountType == AppConstants.trainer;

    int numSubSections = signupModel.accountType == AppConstants.business ? 2 : 3;

    return SignupTemplate(showTitle: false, title: _title(signupModel.accountType), content: [
      Expanded(
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
          child: _title(signupModel.accountType) == AppLanguage.business
              ? SingleChildScrollView(child: BusinessOnlyFields())
              : SingleChildScrollView(child: NonBusinessFields()),
        ),
        if(!widget.isKeyboardOpen)
          BubbleArrowsPageNavigation(
              currentIndex: signupModel.subSectionIndex,
              numberOfSections: numSubSections,
              backArrowOnTap: () => setState(
                  () => signupModel.subSectionIndex != 0 ? signupModel.subSectionIndex-- : null),
              frontArrowOnTap: () {
                if (signupModel.subSectionIndex == 1) {
                  signupModel.signupIssueAlertbox(context, signupModel.validateDoctorateDegree());
                }
                if (signupModel.accountType == AppConstants.expert &&
                    signupModel.canAdvance == true) {
                  setState(() {
                    signupModel.subSectionIndex++;
                    signupModel.canAdvance = false;
                  });
                }
                if (signupModel.accountType != AppConstants.expert) {
                  setState(() => signupModel.subSectionIndex++);
                }
              })
      ]))
    ]);
  }

  String _title(String userType) {
    switch (userType) {
      case AppConstants.business:
        return AppLanguage.business;
      case AppConstants.expert:
        return AppLanguage.expert;
      case AppConstants.trainer:
        return AppLanguage.trainer;
      default:
        return AppConstants.noTitleValue;
    }
  }
}
