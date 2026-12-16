import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/eval.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/buttons.dart';

class ProgramSelector extends StatelessWidget {
  const ProgramSelector(
      {super.key,
      required this.onChanged,
      required this.programs,
      required this.database,
      required this.eval,
      required this.userId,
      this.initialProgramId,
      required this.canAddRating});

  final List programs;
  final Database database;
  final String userId;
  final List<Eval> eval;
  final bool canAddRating;
  final String? initialProgramId;
  final Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    final options = (programs.isNotEmpty)
        ? programs.map<String>((e) => e.title).toList()
        : <String>[];
    final values = (programs.isNotEmpty)
        ? programs.map<String>((e) => e.id).toList()
        : <String>[];
    return Expanded(
      child: CustomDropDown(
        options: options,
        values: values,
        initialValue: initialProgramId,
        color: AppColors.transparent,
        width: double.infinity,
        height: Dimensions.ACTION_STEP_INPUT_HEIGHT,
        showborder: false,
        dropDownIcon: Transform.rotate(
          angle: pi/2,
          alignment: Alignment.center,
          child: Icon(Icons.play_arrow,
            size: 35,
            color: canAddRating ? AppColors.white : AppColors.black)),
            iconColor: AppColors.transparent,
            hint: AppLanguage.selectProgram,
            onChanged: (String value) => onChanged(value),
          ),
    );
  }
}
