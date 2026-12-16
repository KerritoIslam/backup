import 'package:flutter/material.dart';
import 'package:mura/models/signup_model.dart';
import 'non_business_sub_sections.dart/sub_section_1.dart';
import 'non_business_sub_sections.dart/sub_section_2.dart';
import 'non_business_sub_sections.dart/sub_section_3.dart';

class NonBusinessFields extends StatefulWidget {
  NonBusinessFields({Key? key}) : super(key: key);

  @override
  State<NonBusinessFields> createState() => _NonBusinessFieldsState();
}

class _NonBusinessFieldsState extends State<NonBusinessFields> {
  bool shownCertPu = false; 
  late SignupModel signupModel;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    switch (signupModel.subSectionIndex) {
      case 0:
        return SubSection1(shownCertPu: shownCertPu, onChangeShowCertPu: () => setState(() => shownCertPu = true));
      case 1:
        return SubSection2();
      case 2:
        return SubSection3();
      default:
        return Container();
    }
  }
}