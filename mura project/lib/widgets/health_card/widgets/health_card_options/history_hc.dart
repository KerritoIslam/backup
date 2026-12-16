import 'package:flutter/material.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/widgets/health_option_box.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/health_card/health_card.dart';
import 'package:mura/widgets/health_card/model/health_card_data.dart';

class HealthCardBoxHistory extends StatelessWidget {
  const HealthCardBoxHistory({
    super.key,
    required this.healthCardUserId,
    required this.program,
    required this.healthData,
    required this.alreadyInProgram,
  });
  final String healthCardUserId;
  final Program? program;
  final HealthData healthData;
  final bool alreadyInProgram;

  @override
  Widget build(BuildContext context) {
    return HealthOptionBox(
      boxText: AppLanguage.history, 
      onButtonPressed: () {}, 
      showPencil: true, 
      showDisc: false,
      healthCardUserId: healthCardUserId,
      program: program,
      selectedOptionBox: HealthOptionButton.history,
      title: AppLanguage.history,
      healthData: healthData,
      alreadyInProgram: alreadyInProgram,
    );
  }
}