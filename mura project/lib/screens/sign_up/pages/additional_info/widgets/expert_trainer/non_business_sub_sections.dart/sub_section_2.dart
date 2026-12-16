import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/pages/additional_info/widgets/header.dart';
import 'package:mura/widgets/space.dart';
import 'widgets/degrees/degrees.dart';

class SubSection2 extends StatelessWidget {
  SubSection2({Key? key, }) : super(key: key);
  late SignupModel signupModel;
  
  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    signupModel.mainInputFlex = SignupFlex.large;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Header(text: AppLanguage.degreesSubtitle, topPadding: false, bottomSpace: false,),
        Space(customHeight: Dimensions.SLIM_MARGIN,),
        Degrees()
      ]
    );
  }

}