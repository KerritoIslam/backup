import 'package:flutter/material.dart';
import 'package:mura/models/signup_model.dart';
import 'business_sub_sections/sub_section_1.dart';
import 'business_sub_sections/sub_section_2.dart';

class BusinessOnlyFields extends StatelessWidget {
  BusinessOnlyFields({Key? key}) : super(key: key);

  late SignupModel signupModel;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    switch (signupModel.subSectionIndex) {
      case 0:
        return SubSection1();
      case 1:
        return SubSection2();
      default:
        return Container();
    }
  }
}