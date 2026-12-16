import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/bubble_tag.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/extensions/border.dart';

class PersonalProgramAvailabilityFrequencyBubbles extends StatelessWidget {
  const PersonalProgramAvailabilityFrequencyBubbles({
    super.key,
    required this.program,
    required this.onChangeProgram
  });
  
  final Program program;
  final Function(Program) onChangeProgram;

  @override
  Widget build(BuildContext context) {
    List<Frequency> frequencies = Frequency.allFrequencies;
    int numRows = (frequencies.length / 3).ceil();
    return Column(
      children: List.generate(numRows, (rowIndex) {
        int numCols = rowIndex == numRows - 1 ? frequencies.length % 3 : 3;
        return Padding(
          padding: EdgeInsets.only(bottom: Dimensions.SLIM_MARGIN),
          child: Row(
          children: List.generate(
            numCols,
            (colIndex) {
              int itemIndex = rowIndex * 3 + colIndex;
              Frequency currValue = frequencies.elementAt(itemIndex);
              bool selected = program.availableFrequencies!
                .where((freq) => freq == currValue).isNotEmpty;
              return Expanded(
                child: TappableContainer(
                  padding: EdgeInsets.only(right: colIndex != numCols - 1 ? Dimensions.THIN_MARGIN : 0),
                  height: MediaQuery.of(context).size.height * .044, 
                  child: BubbleTag(
                    text: currValue.displayName,
                    fontSize: FontSize.normalPlus,
                    fontHeight: 1.5,
                    fontColor: selected ? FontColor.white : FontColor.deepBlue,
                    useWrap: false,
                    color: selected ? AppColors.mainAccent : AppColors.transparent,
                    borderRadius: BorderRadiusExtension.thickBorderRadius,
                    border: Border.all(
                      color: selected ? AppColors.mainAccent : AppColors.thickWhiteBorder,
                      width: AppConstants.thickWhiteBorderWidth
                    ),
                    horizontalPadding: Dimensions.THIN_MARGIN,
                    fillFullWidth: true,
                  ),
                  onTap: () {
                    Program updatedProgram = Program.fromMap(program.toMap());
                    bool contains = updatedProgram.availableFrequencies!
                      .where((freq) => freq == currValue).isNotEmpty;
                    if (contains) {
                      updatedProgram.availableFrequencies!.remove(currValue);
                    } else {
                      updatedProgram.availableFrequencies!.add(currValue);
                    }  
                    onChangeProgram(updatedProgram);
                  },
                )
              );
            }
          )
        )
        );
      })
    );
  }
}