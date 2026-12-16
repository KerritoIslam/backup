import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/screens/sign_up/widgets/signup_input.dart';
import 'package:mura/widgets/text_display.dart';

class CertificationInput extends StatelessWidget {
  CertificationInput(
      {Key? key,
      required this.index,
      required this.hintText,
      required this.onTap,
      required this.onChange,
      this.isEnabled,
      this.validation})
      : super(key: key);

  int index;
  String hintText;
  VoidCallback onTap;
  late SignupModel signupModel;
  bool? isEnabled;
  final Function? validation;
  final Function? onChange;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);

    return SignupInput(
      border: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.white),
          borderRadius: BorderRadius.horizontal(
              right: Radius.circular(Dimensions.CARD_ROUNDING))),
      isEnabled: isEnabled,
      onChanged: (value) {
        //signupModel.setCertificate(index, value);
        onChange!(value);
      },
      onTap: () => onTap(),
      hintText: hintText,
      initText: signupModel.credentials.certifications![index].acronym,
      fontSize: FontSize.normal.fontSize,
      textAlign: TextAlign.start,
      validation: (value) => validation != null ? validation!(value) : null,
    );
  }
}
