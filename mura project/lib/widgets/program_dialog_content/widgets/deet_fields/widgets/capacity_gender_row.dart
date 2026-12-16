import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/seek/widgets/men_women_selector.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/program_dialog_content/functions/check_if_active.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';


class CapacityGenderRow extends StatefulWidget {
  const CapacityGenderRow({
    super.key,
    required this.program,
    required this.iconSize,
    required this.capacityController,
    required this.onChangeProgram,
  });

  final Program program;
  final double iconSize;
  final TextEditingController capacityController;
  final Function(Program) onChangeProgram;

  @override
  State<CapacityGenderRow> createState() => _CapacityGenderRowState();
}

class _CapacityGenderRowState extends State<CapacityGenderRow> {
  bool newValue = true;

  bool showCapacityError = false;

  @override
  Widget build(BuildContext context) {
    newValue = widget.program.closeWhenBegins ?? true;
    return Row(
      children: [
        _capacitySection(context),
        Space(),
        _genderSection(context),
        Space(),
      ],
    );
  }

  Widget _capacitySection(context) =>
    Expanded(
      flex: 8,
      child: Column(
        children: [
          BorderLabelledBox(
            title: AppLanguage.capacity,
            opacity: (widget.program.isActive || (widget.program.isGroup != null && !widget.program.isGroup!)) ? AppConstants.disabledOpacity : 1,
            child: Row(
              children: [
                _capacityInput(context),
                Space(spacing: Spacing.xsmall,),
                _closeWhenBeginsCheckbox(context),
                // _closeWhenBeginsLabel
              ]
            ),
          ),
        ]
      ),
    );

  Widget _genderSection(context) =>
    Expanded(
      flex: 3,
      child: _genderSelector(context)
    );

  Widget _capacityInput(context) =>
    Expanded(
      flex: 2,
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              _capacityInputOnTap(context);
              _closedWhenBeginsCheckboxOnChanged(context, newValue);
            },
            child: DialogInputField(
              textAlign: TextAlign.left,
              prefix: '# ',
              controller: widget.capacityController,
              type: DialogInputType.int,
              onSubmitted: _capacityInputOnChange,
              disabled: !(widget.program.isGroup ?? true) || widget.program.isActive,
            )
          ),
          if(showCapacityError && widget.program.isGroup!) FittedBox(
            child: 
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
              child: TextDisplay(
               text: AppLanguage.programCreateCapacityLessThanTwoError,
               fontColor: FontColor.error,
              ),
            )
          ),
        ],
      )
    );

  Widget _closeWhenBeginsCheckbox(context) =>
    Expanded(
      flex: 2,
      child: GestureDetector(
        onTap: (){
          newValue = !newValue;
          _closedWhenBeginsCheckboxOnChanged(context, newValue);
        },
        child: Container(
          padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
          decoration: BoxDecoration(
            border: Border.all(
              color: widget.program.closeWhenBegins ?? true ?AppColors.thickWhiteBorder : AppColors.mainAccent,
              width: AppConstants.thickWhiteBorderWidth,
            ),
            borderRadius: BorderRadiusExtension.thickBorderRadius,
            color: widget.program.closeWhenBegins ?? true ? Colors.transparent : AppColors.mainAccent,
          ),
          child: TextDisplay(
            textAlign: TextAlign.center,
            text: AppLanguage.closeWhenBegins, 
            fontSize: FontSize.normal, 
            fontColor: widget.program.closeWhenBegins ?? true ? FontColor.darkest : FontColor.white ,
            fontWeight: FontWeight.bold
          ),
        ),
      )
    );

  Widget _genderSelector(context) =>
    SizedBox(
      height: MediaQuery.of(context).size.height * .135,
      child: BorderLabelledBox(
        noPadding: true,
        title: AppLanguage.For,
        opacity: widget.program.isActive ? AppConstants.disabledOpacity : 1,
        child: MenWomenSelector(
          isProgramOrSeshDialog: true,
          onTapWomenFilter: () => _womenFilterOnTap(context),
          womenSelected: widget.program.forWomen, 
          onTapMenFilter: () => _menFilterOnTap(context),
          menSelected: widget.program.forMen, 
          iconSize: widget.iconSize
        ),
      ),
    );

  void _capacityInputOnTap(context) {
    checkIfProgramActive(context, widget.program,
      actionIfInactive: () {
        if (!(widget.program.isGroup ?? true)) {
          () => AppDialog.messageDialog(
            context,
            message: AppLanguage.capacityDisabledWarning
          );
        }
      }
    );
  }

  void _capacityInputOnChange(String value) {
    if(widget.program.isGroup!= null && widget.program.isGroup! && (int.tryParse(widget.capacityController.text) ?? 1) < 2){
      setState(() {
        showCapacityError = true;
        widget.capacityController.text = '';
      });
    } else {
      setState(() {
        showCapacityError = false;
      });
      _programChange((updatedProgram) {
        updatedProgram.capacity = int.tryParse(widget.capacityController.text);
      });
    }
  } 

  void _closedWhenBeginsCheckboxOnChanged(context, newValue) {
    checkIfProgramActive(context, widget.program,
      actionIfInactive: () =>
        _programChange((updatedProgram) {
          if (updatedProgram.isGroup ?? true) {
            updatedProgram.closeWhenBegins = newValue;
          } else {
            AppMethods.showToast(context, message: AppLanguage.closeWhenItBeginsDisabledWarning);
          }
        })
    );
  }

  void _womenFilterOnTap(context) => 
    checkIfProgramActive(context, widget.program,
      actionIfInactive: () =>
        _programChange((updatedProgram) => 
          updatedProgram.forWomen = !updatedProgram.forWomen)
    );

  void _menFilterOnTap(context) => 
    checkIfProgramActive(context, widget.program,
      actionIfInactive: () =>
        _programChange((updatedProgram) => 
          updatedProgram.forMen = !updatedProgram.forMen)
    );

  void _programChange(Function(Program) programChange) {
    Program updatedProgram = Program.fromMap(widget.program.toMap());
    programChange(updatedProgram);
    widget.onChangeProgram(updatedProgram);
  }
}