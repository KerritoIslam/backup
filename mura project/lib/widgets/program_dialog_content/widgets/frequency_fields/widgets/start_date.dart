import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/input_fields/dialog_date_chooser.dart';
import 'package:mura/widgets/program_dialog_content/functions/check_if_active.dart';

class ProgramStartDateField extends StatelessWidget {
  const ProgramStartDateField({
    super.key,
    required this.program,
    required this.onProgramChange
  });

  final Program program;
  final Function(Program) onProgramChange;

  @override
  Widget build(BuildContext context) {
    return DialogDateChooser(
      value: program.startDate,
      promptText: AppLanguage.startDate,
      onSelected: _dateOnSelected,
      initialTapAction: () => checkIfProgramActive(context, program),
      disabled: program.isActive,
    );
  }

  void _dateOnSelected(DateTime value) {
    Program updatedProgram = Program.fromMap(program.toMap());
    updatedProgram.startDate = value;
    updatedProgram.goal?.startDate = value;
    if(updatedProgram.frequency != null && updatedProgram.frequency!.isMonthlyOrMore){
      updatedProgram.occurrences!.monthlyOccurrenceType = value.monthlyOccurrenceType;
      if (updatedProgram.goal != null && updatedProgram.goal!.steps != null) {
      debugPrint(updatedProgram.goal!.steps.toString());
      for (var actionStep in updatedProgram.goal!.steps!) {
        actionStep.monthlyOccurrenceType = updatedProgram.startDate!.monthlyOccurrenceType;
      }
      }
    }
    onProgramChange(updatedProgram);
  }
}