import 'package:flutter/material.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/widgets/age.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/widgets/height_input.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/widgets/weight_input.dart';

class HealthCardTopInputRow extends StatelessWidget {
  const HealthCardTopInputRow({
    super.key,
    required this.dateOfBirth,
    required this.age,
    required this.basedInUs,
    required this.weightController,
    required this.heightFirstController,
    required this.heightSecondController,
    required this.validateSecondHeight,
    required this.currentUserIsHealthCardOwner
  });

  final DateTime? dateOfBirth;
  final int? age;
  final bool basedInUs;
  final TextEditingController weightController;
  final TextEditingController heightFirstController;
  final TextEditingController heightSecondController;
  final Function(TextEditingController, bool) validateSecondHeight;
  final bool currentUserIsHealthCardOwner;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Age
        Expanded(
          flex: 5,
          child: HealthCardAgeInput(
            dateOfBirth: dateOfBirth,
            age: age
          )
        ),
        // Weight
        Expanded(
          flex: 5,
          child: HealthCardWeightInput(
            basedInUs: basedInUs,
            controller: weightController,
            currentUserIsHealthCardOwner: currentUserIsHealthCardOwner
          ),
        ),
        // Height
        Expanded(
          flex: basedInUs ? 5 : 4,
          child: HealthCardHeightInput(
            basedInUs: basedInUs,
            firstController: heightFirstController,
            secondController: heightSecondController,
            validateSecondHeight: validateSecondHeight,
            currentUserIsHealthCardOwner: currentUserIsHealthCardOwner
          )
        )
      ]
    );
  }
}