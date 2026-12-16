import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/widgets/program_dialog_content/widgets/availability_fields/widgets/frequency_bubbles.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/input_fields/dialog_days_of_the_week_chooser.dart';

class AvailabilityFields extends StatelessWidget {
  const AvailabilityFields({
    super.key,
    required this.program,
    required this.onChangeProgram
  });

  final Program program;
  final Function(Program) onChangeProgram;

  @override
  Widget build(BuildContext context) {
    return Padding(  
      padding: EdgeInsets.all(Dimensions.NORMAL_SPACE),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BorderLabelledBox(
            title: AppLanguage.frequencies,
            child: PersonalProgramAvailabilityFrequencyBubbles(program: program, onChangeProgram: onChangeProgram)
          ),
          BorderLabelledBox(
            title: AppLanguage.days,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DialogDaysOfTheWeekChooser(
                  onTap: (int index) {
                    Program updatedProgram = Program.fromMap(program.toMap());
                    updatedProgram.availableDays.contains(index) 
                      ? updatedProgram.availableDays.remove(index)
                      : updatedProgram.availableDays.add(index);
                    onChangeProgram(updatedProgram);
                  },
                  days: program.availableDays,
                  padding: EdgeInsets.symmetric(horizontal: Dimensions.SMALLER_SPACE),
                )
              ]
            ),
          ),
          BorderLabelledBox(
            title: AppLanguage.periods,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:[
                ToggleButtons(
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width*.25, minHeight: MediaQuery.of(context).size.height*.04),
                  onPressed: (int index) {
                    Program updatedProgram = Program.fromMap(program.toMap());
                    String key = updatedProgram.availablePeriods.keys.toList()[index];
                    bool value = updatedProgram.availablePeriods.values.toList()[index];
                    updatedProgram.availablePeriods[key] = !value;
                    onChangeProgram(updatedProgram);
                  },
                  isSelected: program.availablePeriods.values.toList(),
                  fillColor: AppColors.mainAccent,
                  borderColor: AppColors.thickWhiteBorder,
                  borderRadius: BorderRadiusExtension.thickBorderRadius,
                  borderWidth: AppConstants.thickWhiteBorderWidth,
                  selectedBorderColor: AppColors.mainAccent,
                  children: _buildChildren(program),
                )
              ]
            ),
          ),
        ]
        )
    );
  }
  List<Widget> _buildChildren(updatedProgram){
    List<Widget> listOfWidgets = [];
    List<String> days = [AppLanguage.mornings,AppLanguage.afternoons,AppLanguage.evenings];
    for(int index = 0; index < 3; index++){
      Program updatedProgram = Program.fromMap(program.toMap());
      String key = updatedProgram.availablePeriods.keys.toList()[index];
      // bool value = updatedProgram.availablePeriods.values.toList()[index];

      listOfWidgets.add(
        Text(
          days[index],
          style: TextStyle(
            fontSize: FontSize.normalPlus.fontSize,
            fontWeight: FontWeight.bold,
            color: updatedProgram.availablePeriods.containsKey(key) ? updatedProgram.availablePeriods[key]! ? AppColors.white : AppColors.deepBlue : AppColors.deepBlue
          )
        )
      );
    }
    return listOfWidgets;
  }
}