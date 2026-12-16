import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/input_fields/dialog_dropdown.dart';

class ProgramFrequencyDropdown extends StatelessWidget {
  const ProgramFrequencyDropdown({
    super.key,
    required this.program,
    required this.onProgramChange,
    this.onFreqChange
  });

  final Program program;
  final Function(Program) onProgramChange;
  final VoidCallback? onFreqChange;

  @override
  Widget build(BuildContext context) {
    List<Frequency> frequencies = Frequency.allFrequencies;
    return DialogDropdown(
        leadingIconColor: FontColor.deepBlue,
        value: program.frequency?.getConstant,
        hint: AppLanguage.frequency,
        labels: frequencies.map((freq) => freq.displayNameWithOccurrenceWeekNumber(program.startDate)).toList(),
        values: frequencies.map((freq) => freq.getConstant ?? "").toList(),
        onChanged: (String? value){
          Program updatedProgram = Program.fromMap(program.toMap());
          updatedProgram.frequency = Frequency.getFromConstant(value);
        // Change all existing AS to match 
          if (updatedProgram.goal != null && updatedProgram.goal!.steps != null) {
            for (ActionStep actionStep in updatedProgram.goal!.steps!) {
              actionStep.frequency = updatedProgram.frequency;
            }
          }
          if(updatedProgram.startDate != null && updatedProgram.frequency!.isMonthlyOrMore){
            updatedProgram.occurrences!.monthlyOccurrenceType = updatedProgram.startDate!.monthlyOccurrenceType;
            if (updatedProgram.goal != null && updatedProgram.goal!.steps != null) {
            for (ActionStep actionStep in updatedProgram.goal!.steps!) {
              actionStep.monthlyOccurrenceType = updatedProgram.startDate!.monthlyOccurrenceType;
            }
          }
          }
          onProgramChange(updatedProgram);
          onFreqChange?.call();
        },
      );
  }
}