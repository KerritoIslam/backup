import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/widgets/text_display.dart';

class SubTypeButtons extends StatefulWidget {
  SubTypeButtons({Key? key}) : super(key: key);

  @override
  State<SubTypeButtons> createState() => _SubTypeButtonsState();
}

class _SubTypeButtonsState extends State<SubTypeButtons> {
  late SignupModel signupModel;

  late List<String> subtypeOptions;

  late List<String> subtypeValues;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);

    // if(!_subTypes(signupModel.accountType)
    //     .contains(signupModel.subType)){
    //   signupModel.subType = [];
    // }
    if(signupModel.accountType == AppConstants.business){
      subtypeOptions = AppLanguage.businessTypes;
      subtypeValues = AppConstants.businessTypes;
    }
    else if (signupModel.accountType == AppConstants.expert) {
      subtypeOptions = AppLanguage.expertTypes;
      subtypeValues = AppConstants.expertTypes;
    } else {
      subtypeOptions = AppLanguage.trainerTypes;
      subtypeValues = AppConstants.trainerTypes;
    }

    return Wrap(
      runSpacing: Dimensions.NORMAL_SPACE,
      spacing: Dimensions.NORMAL_SPACE,
      alignment: WrapAlignment.center,
      children: List.generate(subtypeOptions.length, 
        (index) => _typeButton(index)
      ),
    );
  }

  Widget _typeButton(int index) {
    return GestureDetector(
      onTap: () => _typeButtonOnTap(index),
      child: Container(
        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width * .2),
        padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
        decoration: BoxDecoration(
            color: signupModel.subType.contains(subtypeValues[index]) ? AppColors.mainAccent : AppColors.white,
            borderRadius: BorderRadius.all(Radius.circular(Dimensions.SMALL_CARD_ROUNDING))
        ),
        child: TextDisplay(
            text: subtypeOptions[index],
            fontWeight: FontWeight.bold,
            fontColor: FontColor.primary,
            textAlign: TextAlign.center,
        ),
      )
    );
  }

  void _typeButtonOnTap(int index) {
    if (signupModel.accountType == AppConstants.business) {
      signupModel.subType = [];
      signupModel.addSubType(subtypeValues[index]);
    } else {
      signupModel.subType.contains(subtypeValues[index]) 
        ? signupModel.removeSubType(subtypeValues[index]) : signupModel.addSubType(subtypeValues[index]);
    }
  }

  List<String> _subTypes(String userType){
    switch(userType){
      case AppConstants.business:
        return AppConstants.businessTypes;
      case AppConstants.expert:
        return AppConstants.expertTypes;
      case AppConstants.trainer:
        return AppConstants.trainerTypes;
      default:
        return [];
    }
  }
}