import 'package:flutter/material.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/widgets/health_option_box.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/health_card/health_card.dart';
import 'package:mura/widgets/health_card/model/health_card_data.dart';

class HealthCardBoxBasics extends StatelessWidget {
  const HealthCardBoxBasics({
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
      boxText: AppLanguage.basics, 
      onButtonPressed: () {}, 
      showPencil: true, 
      showDisc: false,
      healthCardUserId: healthCardUserId,
      program: program,
      alreadyInProgram: alreadyInProgram,
      selectedOptionBox: HealthOptionButton.basics,
      title: AppLanguage.basics, 
      healthData: healthData
    );
  }
}