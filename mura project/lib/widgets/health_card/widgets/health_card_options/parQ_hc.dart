import 'package:flutter/material.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/widgets/health_option_box.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/health_card/health_card.dart';
import 'package:mura/widgets/health_card/model/health_card_data.dart';

class HealthCardBoxParQ extends StatelessWidget {
  const HealthCardBoxParQ({
    super.key,
    required this.healthCardUserId,
    required this.program,
    required this.alreadyInProgram,
    required this.healthData,
  });
  final String healthCardUserId;
  final Program? program;
  final bool alreadyInProgram;
  final HealthData healthData;

  @override
  Widget build(BuildContext context) {
    return HealthOptionBox(
      boxText: AppLanguage.parQ, 
      onButtonPressed: () {}, 
      showPencil: true, 
      showDisc: false,
      healthCardUserId: healthCardUserId,
      program: program,
      selectedOptionBox: HealthOptionButton.parQ,
      title: AppLanguage.parQ, 
      alreadyInProgram: alreadyInProgram,
      healthData: healthData
    );
  }
}