import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/occurrence_scheduler.dart';
import 'package:mura/widgets/program_dialog_content/widgets/frequency_fields/widgets/frequency_dropdown.dart';
import 'package:mura/widgets/program_dialog_content/widgets/frequency_fields/widgets/start_date.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/space.dart' as sp;

class FrequencyFields extends StatelessWidget {
  const FrequencyFields(
      {super.key,
      required this.program,
      required this.onProgramChange,
      required this.onFreqChange});

  final dynamic program;
  final Function(dynamic) onProgramChange;
  final VoidCallback onFreqChange;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_SPACE),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          (program is Program)
              ? Row(children: [
                  Expanded(
                      child: ProgramFrequencyDropdown(
                    program: program,
                    //     onProgramChange : onProgramChange,
                    onProgramChange: (value) => onProgramChange(value),

                    onFreqChange: onFreqChange,
                  )),
                  Space(spacing: Spacing.small),
                  Expanded(
                      child: ProgramStartDateField(
                    program: program,
                    onProgramChange: (value) => onProgramChange(value),

                    //onProgramChange: onProgramChange,
                  ))
                ])
              : Container(),
          sp.Space(),
          OccurrenceScheduler(
            seshProgram: program,
            onSeshProgramChange: (dynamic updatedProgram){
              onProgramChange(updatedProgram);
            },
          )
        ]));
  }
}
