import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/program_virtual_password.dart';
import 'package:mura/widgets/sesh_program_location_chooser.dart';
import 'border_labelled_box.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class LocationRow extends StatelessWidget {
  const LocationRow({
    super.key,
    required this.program,
    required this.onChangeProgram, 
    required this.linkTextEditingController, 
    required this.formKey,
    required this.autovalidateMode, 
    required this.disableAutoValidation, 
    required this.setOriginalLink, 
    required this.originalLink,
  });

  final Function() disableAutoValidation;
  final Program program;
  final Function(Program) onChangeProgram;
  final TextEditingController linkTextEditingController;
  final GlobalKey<FormState> formKey;
  final Function(String value) setOriginalLink;
  final String originalLink;
  final AutovalidateMode autovalidateMode;
  
  @override
  Widget build(BuildContext context) {
    return BorderLabelledBox(
    title: AppLanguage.location,
    width: double.infinity, 
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.067,
          width: double.infinity,
          child: SeshProgramLocationChooser(
            onChangedSeshProgram: (programSesh) => onChangeProgram(programSesh),
            setOriginalLink: setOriginalLink,
            originalLink: originalLink,
            textEditingController: linkTextEditingController,
            seshProgram: program, 
            onSelected: (Map<String, dynamic> value) {
              Program updatedProgram = Program.fromMap(program.toMap());
              updatedProgram.location = value[AppConstants.location];
              updatedProgram.address = value[AppConstants.address];
              onChangeProgram(updatedProgram);
            }
          ),
        ),
        Space(spacing: Spacing.small,),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (program.isVirtual)
                SeshProgramVirtualPassword(
                  program: program,
                  onChangedProgram: onChangeProgram,
                  formKey: formKey,
                  autovalidateMode: autovalidateMode,
                ),
            Spacer(),
            GestureDetector(
              onTap: (){
                _onCheckedIsOnlyVirtual();
                disableAutoValidation();
              },
              child: Container(
                padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: !program.isOnlyVirtual?AppColors.thickWhiteBorder : AppColors.mainAccent,
                    width: AppConstants.thickWhiteBorderWidth,
                  ),
                  borderRadius: BorderRadiusExtension.thickBorderRadius,
                  color: !program.isOnlyVirtual? Colors.transparent : AppColors.mainAccent,
                ),
                child: TextDisplay(
                text: AppLanguage.onlyVirtual, 
                fontSize: FontSize.normal, 
                fontColor: program.isOnlyVirtual? FontColor.white : FontColor.darkest,
                fontWeight: FontWeight.bold
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    );
  }

  void _onCheckedIsOnlyVirtual() {
    Program updatedProgram = Program.fromMap(program.toMap());
    updatedProgram.isOnlyVirtual = !updatedProgram.isOnlyVirtual;
    if (updatedProgram.isOnlyVirtual) {
      updatedProgram.inPerson = false;
      updatedProgram.isVirtual = true;
      updatedProgram.inGym = false;
      updatedProgram.inPool = false;
      updatedProgram.inStudio = false;
      updatedProgram.isOutdoors = false;
      updatedProgram.isOnField = false;
      updatedProgram.isIndoors = false;
      updatedProgram.homeVisit = false;
      updatedProgram.onCourt = false;
    } else {
      updatedProgram.inPerson = false;
      updatedProgram.isVirtual = false;
      updatedProgram.inGym = false;
      updatedProgram.inPool = false;
      updatedProgram.inStudio = false;
      updatedProgram.isOutdoors = false;
      updatedProgram.isOnField = false;
      updatedProgram.isIndoors = false;
      updatedProgram.homeVisit = false;
      updatedProgram.onCourt = false;
    }
    onChangeProgram(updatedProgram);
  }
}