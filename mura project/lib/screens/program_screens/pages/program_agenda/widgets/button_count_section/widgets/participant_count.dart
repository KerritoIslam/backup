import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/text_display.dart';

class ParticipantCount extends StatelessWidget {
  const ParticipantCount({super.key, required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(3)),
        child: TextDisplay(
            text: program.capacityRemainingString,
            fontSize: FontSize.xlarge,
            fontWeight: FontWeight.bold));
  }

  String get programGenderString {
    if (program.forMen && program.forWomen) {
      return AppLanguage.folks;
    } else if (program.forWomen) {
      return AppLanguage.ladies;
    } else if (program.forMen) {
      return AppLanguage.fellas;
    } else {
      return "";
    }
  }
}
