import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/occurrence_scheduler.dart';
import 'package:mura/widgets/date_chooser.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/input_fields/dialog_dropdown.dart';

class RecurrenceWidget extends StatelessWidget {
  const RecurrenceWidget({
    super.key,
    this.isDisabled = false,
    required this.sesh,
    required this.onSeshChanged,
    this.recurFreqDDValue,
  });
  final bool isDisabled;
  final Sesh sesh;
  final Function(Sesh) onSeshChanged;
  final String? recurFreqDDValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Space(spacing: Spacing.small,),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: (){
                  if(!isDisabled){
                     sesh.isRecurring = !sesh.isRecurring;
                     onSeshChanged(sesh); 
                  }
                },
                child: Opacity(
                  opacity: isDisabled ? AppConstants.disabledOpacity : 1,
                  child: Container(
                    padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: !sesh.isRecurring ?AppColors.thickWhiteBorder : AppColors.mainAccent,
                        width: AppConstants.thickWhiteBorderWidth,
                      ),
                      borderRadius: BorderRadiusExtension.thickBorderRadius,
                      color: !sesh.isRecurring ? Colors.transparent : AppColors.mainAccent,
                    ),
                    child: TextDisplay(
                    textAlign: TextAlign.center,
                    text: AppLanguage.recurring, 
                    fontSize: FontSize.large, 
                    fontColor: sesh.isRecurring? FontColor.white : FontColor.darkest,
                    fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ),
            ),
            Space(),
            Expanded(
              child: !sesh.isRecurring ? Text('') : DialogDropdown(
                  leadingIconColor: FontColor.deepBlue,
                  defaultValue: AppConstants.weekly,
                  value: sesh.recurrenceFrequency?.getConstant,
                  labels: _frequencyLanguage,
                  values: _frequencyConstants,
                  hint: AppLanguage.access,
                  onChanged: (String? value){
                    sesh.recurrenceFrequency = Frequency.getFromConstant(value!);
                }
              ),
            ),
          ],
        ),
        
        if (sesh.isRecurring)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Space(),
              BorderLabelledBox(
                title: AppLanguage.dates,
                child: Row(
                  children: [
                    Space(),
                    Space(),
                    Space(),
                    Expanded(
                      flex: 8,
                      child: DateChooser(
                        promptText: AppLanguage.startDate,
                        horizontalPadding: Dimensions.NORMAL_MARGIN,
                        thickWhiteBorder: true,
                        onSelected: (DateTime value) {
                            sesh.recurrenceStartDate = DateTime(
                              value.year, value.month, value.day, 
                              sesh.recurrenceStartDate != null ? sesh.recurrenceStartDate!.hour : value.hour, 
                              sesh.recurrenceStartDate != null ? sesh.recurrenceStartDate!.minute : value.minute
                            );
                            sesh.startTime = sesh.recurrenceStartDate;
                          onSeshChanged(sesh);
                        },
                        initialValue: sesh.recurrenceStartDate,
                        fontColor: sesh.recurrenceStartDate == null ? FontColor.white : FontColor.deepBlue,
                      )
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 5,
                        color: AppColors.white,
                        child: Text(''),
                      )
                    ),
                    Expanded(
                      flex: 8,
                      child: DateChooser(
                        horizontalPadding: Dimensions.NORMAL_MARGIN,
                        promptText: AppLanguage.endDate,
                        thickWhiteBorder: true,
                        onSelected: (DateTime value) {
                          sesh.recurrenceEndDate = DateTime(
                            value.year, value.month, value.day, 
                            sesh.recurrenceEndDate != null ? sesh.recurrenceEndDate!.hour : value.hour, 
                            sesh.recurrenceEndDate != null ? sesh.recurrenceEndDate!.minute : value.minute
                          );
                          onSeshChanged(sesh);
                        },
                        initialValue: sesh.recurrenceEndDate,
                        fontColor: sesh.recurrenceEndDate == null ? FontColor.white : FontColor.deepBlue,
                      ),
                    ),
                    Space(),
                    Space(),
                    Space(),
                  ]
                ),
              ),
              OccurrenceScheduler(
                seshProgram: sesh, 
                onSeshProgramChange: (dynamic updatedSesh){
                  onSeshChanged(updatedSesh) ;
                },
              ),
            Space(),
          ]
        ),
        Space(spacing: Spacing.small,),
      ]
    );
  }
  List<String> get _frequencyConstants => [AppConstants.weekly, AppConstants.biweekly, AppConstants.triweekly, AppConstants.monthly];
  List<String> get _frequencyLanguage => [AppLanguage.weekly, AppLanguage.biweekly, AppLanguage.triweekly, AppLanguage.monthly];
}