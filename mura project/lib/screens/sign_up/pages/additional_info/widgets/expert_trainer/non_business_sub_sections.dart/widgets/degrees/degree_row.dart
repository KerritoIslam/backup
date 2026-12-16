import 'package:flutter/material.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/objects/credentials.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/text_display.dart';

class DegreeRow extends StatelessWidget {
  DegreeRow({Key? key, required this.headerText, required this.index, required this.onTap}) : super(key: key);

  String headerText;
  int index;
  VoidCallback onTap;
  late SignupModel signupModel;
  List<Degree> degrees = [
    Degree(fullText: "fullText", year: 2024, isVerified: false, degreeImage: "")
  ];
  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);

    return Row(
      children: [
        Expanded(
          child: TextDisplay(text: headerText)
        ),
        Expanded(
          flex: 2,
          child: _degreeInput(index)
        )
      ]
    );
  }

  Widget _degreeInput(int index) {
    return SignupInput(
      onChanged: (value) => signupModel.setDegree(index, degrees),
      hintText: "",
      initText: signupModel.credentials.degrees![index].fullText,
      fontSize: FontSize.small.fontSize,
      onTap: () => onTap(),
    );
  }
}