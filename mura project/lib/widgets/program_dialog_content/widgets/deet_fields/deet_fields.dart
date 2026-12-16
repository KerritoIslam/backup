import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/first_experience.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/input_fields/tags_input_field.dart';
import 'package:mura/widgets/program_dialog_content/functions/comma_delimited_validate.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/program_dialog_content/functions/check_if_active.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/capacity_gender_row.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/location_row.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/mode_row.dart';
import 'package:mura/widgets/program_dialog_content/widgets/deet_fields/widgets/border_labelled_box.dart';

import 'widgets/intensity_age_row.dart';

class DeetFields extends StatefulWidget {
  const DeetFields(
      {super.key,
      required this.program,
      required this.iconSize,
      required this.onChangeProgram,
      required this.onIsGroupChange,
      required this.linkTextEditingController,
      required this.formKey,
      required this.autovalidateMode,
      required this.disableAutoValidation,
      required this.originalLink,
      required this.setOrginalLink})
     ;

  final Function() disableAutoValidation;
  final Program program;
  final double iconSize;
  final String originalLink;
  final Function(String value) setOrginalLink;
  final TextEditingController linkTextEditingController;
  final Function(Program) onChangeProgram;
  final Function(bool) onIsGroupChange;
  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;

  @override
  State<DeetFields> createState() => _DeetFieldsState();
}

class _DeetFieldsState extends State<DeetFields> {
  late final TextEditingController _capacityController;
  late final TextEditingController _disclaimerController;
  late final TextEditingController _welcomeMessageController;
  late final TextEditingController _focusController;
  late final TextEditingController _descriptionController;
  // String? _modesErrorMessage;

  @override
  initState() {
    _capacityController = TextEditingController();
    _disclaimerController = TextEditingController();
    _welcomeMessageController = TextEditingController();
    _focusController = TextEditingController();
    _descriptionController = TextEditingController();
    _capacityController.text = widget.program.capacity?.toString() ?? "";
    _disclaimerController.text = widget.program.disclaimer ?? "";
    _welcomeMessageController.text = widget.program.welcomeMessage ?? "";
    _focusController.text = widget.program.focus.join(", ");
    _descriptionController.text = widget.program.description ?? "";
    super.initState();
  }

  @override
  void dispose() {
    _capacityController.dispose();
    _disclaimerController.dispose();
    _focusController.dispose();
    _descriptionController.dispose();
    _welcomeMessageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_SPACE),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _intensityAgeRow,
            BorderLabelledBox(
              width: double.infinity,
              title: AppLanguage.mode,
              child: Column(
                children: [_modesRow1, _modesRow2, _modesRow3],
              ),
            ),
            _locationRow,
            _capacityGenderRow,
            // if (_modesErrorMessage != null)
            //   _modesErrorMessageText,
            _descriptionInputField,
            _focusInputField,
            _disclaimerInputField,
            _welcomeMessageInputField
          ],
        ));
  }

  Widget get _intensityAgeRow => IntensityAgeRow(
      program: widget.program, iconSize: widget.iconSize, onChangeProgram: widget.onChangeProgram);

  Widget get _capacityGenderRow => CapacityGenderRow(
      program: widget.program,
      iconSize: widget.iconSize,
      capacityController: _capacityController,
      onChangeProgram: widget.onChangeProgram);

  Widget get _locationRow => LocationRow(
      originalLink: widget.originalLink,
      setOriginalLink: widget.setOrginalLink,
      disableAutoValidation: widget.disableAutoValidation,
      autovalidateMode: widget.autovalidateMode,
      formKey: widget.formKey,
      linkTextEditingController: widget.linkTextEditingController,
      program: widget.program,
      onChangeProgram: widget.onChangeProgram);

  Widget get _modesRow1 => FittedBox(
        child: Row(
          children: [
            ModeRow(
              program: widget.program,
              modeFiltersOnPressed: (int index) => _modeFiltersOnPressed(index),
              listStartIndex: 0,
              listEndIndex: 2,
              darkBorder: true,
              opacity: widget.program.isActive ? AppConstants.disabledOpacity : 1,
            ),
            ModeRow(
              program: widget.program,
              modeFiltersOnPressed: (int index) => _modeFiltersOnPressed(index + 2),
              listStartIndex: 2,
              listEndIndex: 4,
            ),
          ],
        ),
      );

  Widget get _modesRow2 => ModeRow(
      opacity: widget.program.isOnlyVirtual ? AppConstants.disabledOpacity : 1,
      program: widget.program,
      modeFiltersOnPressed: (int index) => _modeFiltersOnPressed(index + 4),
      listStartIndex: 4,
      listEndIndex: 8);

  Widget get _modesRow3 => ModeRow(
      opacity: widget.program.isOnlyVirtual ? AppConstants.disabledOpacity : 1,
      program: widget.program,
      modeFiltersOnPressed: (int index) => _modeFiltersOnPressed(index + 8),
      listStartIndex: 8,
      listEndIndex: 12);

  Widget get _descriptionInputField => BorderLabelledBox(
        title: AppLanguage.description,
        noPadding: true,
        child: Padding(
          padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
          child: DialogInputField(
            noBorder: true,
            controller: _descriptionController,
            type: DialogInputType.string,
            multiline: true,
            title: AppLanguage.descriptionHint,
            onChanged: _descriptionOnChange,
            textMaxLength: AppConstants.maxProgramDescriptionLength,
          ),
        ),
      );

  Widget get _focusInputField => BorderLabelledBox(
      title: AppLanguage.focus,
      noPadding: true,
      child: Padding(
          padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
          child: TagsInputField(
            noBorder: true,
            controller: _focusController,
            title: AppLanguage.focusPromptProgram,
            multiline: true,
            type: DialogInputType.string,
            onChanged: _focusOnChange,
            disabled: false,
            validator: (String? value) => commaDelimitedValidate(value, AppLanguage.focus),
          )));

  Widget get _disclaimerInputField => GestureDetector(
      onTap: _checkIfProgramActiveOnTap,
      child: BorderLabelledBox(
          title: AppLanguage.disclaimer,
          opacity: widget.program.isActive ? AppConstants.disabledOpacity : 1,
          noPadding: true,
          child: Padding(
            padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
            child: DialogInputField(
                title: AppLanguage.disclaimerHint,
                noBorder: true,
                controller: _disclaimerController,
                type: DialogInputType.string,
                multiline: true,
                onChanged: _disclaimerOnChange,
                disabled: widget.program.isActive),
          )));

  Widget get _welcomeMessageInputField => GestureDetector(
      onTap: _checkIfProgramActiveOnTap,
      child: BorderLabelledBox(
        title: AppLanguage.welcomeMessage,
        opacity: widget.program.isActive ? AppConstants.disabledOpacity : 1,
        noPadding: true,
        child: Padding(
          padding: EdgeInsets.only(top: Dimensions.SLIM_MARGIN),
          child: DialogInputField(
            noBorder: true,
            controller: _welcomeMessageController,
            type: DialogInputType.string,
            multiline: true,
            title: AppLanguage.welcomeMessageHint,
            textMaxLength: AppConstants.maxProgramWelcomeMessageLength,
            onChanged: _welcomeMessageOnChange,
            disabled: widget.program.isActive,
          ),
        )
      )
    );
  
  // Widget get _modesErrorMessageText =>
  //     Text(_modesErrorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.stopAccent));
  
  void _modeFiltersOnPressed(int index) {
    // setState(() => _modesErrorMessage = null);
    String key = Program.programModeFilters.getListKeys[index];
    if (index >= 2) {
      _programChange((updatedProgram) {
        if (_warningIfGroupOrPersonalNotYetSelected(updatedProgram, key)) {
            _handleModeSelection(updatedProgram, key);
        }
      });
    } else {
      checkIfProgramActive(context, widget.program,
          actionIfInactive: () => _programChange((updatedProgram) {
                if (_warningIfGroupOrPersonalNotYetSelected(updatedProgram, key)) {
                    _handleModeSelection(updatedProgram, key);
            }
              }));
    }
  }

  bool _warningIfGroupOrPersonalNotYetSelected(Program updatedProgram, String key) {
    if (updatedProgram.isGroup == null &&
        ![AppConstants.programModePersonal, AppConstants.programModeGroup].contains(key)) {
      AppMethods.showToast(context, message: AppLanguage.modeMustSelectPersonalGroup);
      return false;
    }
    return true;
  }

  void _handleModeSelection(Program updatedProgram, String key) {
    switch (key) {
      case AppConstants.programModePersonal:
      case AppConstants.programModeGroup:
        _onPersonalOrGroupModeSelect(updatedProgram, key);
        return;
      case AppConstants.programModeInPerson:
        _onInPersonModeSelect(updatedProgram);
        return;
    }
    _handleRemainingModeSelect(updatedProgram, key);
  }

  void _onPersonalOrGroupModeSelect(Program updatedProgram, String key) {
    if (updatedProgram.isGroup != null)
      {
      updatedProgram.isGroup = !updatedProgram.isGroup!;
    } else {
      updatedProgram.isGroup = key == AppConstants.programModeGroup ? true : false;
      AppDialog.messageDialog(context, message: AppLanguage.modePersonalGroupFirstClick);
    }
    if (updatedProgram.isGroup == false){
      updatedProgram = _onPersonalModeSelect(updatedProgram);
    } else{
      updatedProgram = _onGroupModeSelect(updatedProgram);
    }
    widget.onIsGroupChange(updatedProgram.isGroup!);
    widget.onChangeProgram(updatedProgram);
  }

  void _onInPersonModeSelect(Program updatedProgram) {
    if (!updatedProgram.isOnlyVirtual) {
      updatedProgram.inPerson = !updatedProgram.inPerson;
      if (updatedProgram.inPerson) updatedProgram.isVirtual == false;
    } else {
      AppMethods.showToast(context, message: AppLanguage.modeOnlyVirtualErrorMessage);
    }
  }

  void _handleRemainingModeSelect(Program updatedProgram, String key) {
    if (!updatedProgram.isOnlyVirtual) {
      _ifOnlyVirtualNotSelectedModeSelect(updatedProgram, key);
    } else if (![AppConstants.programModePersonal, AppConstants.programModeGroup].contains(key)) {
      AppMethods.showToast(context, message: AppLanguage.modeOnlyVirtualErrorMessage);
    }
  }

  void _ifOnlyVirtualNotSelectedModeSelect(Program updatedProgram, String key) {
    switch (key) {
      case AppConstants.programModeVirtual:
        updatedProgram.isVirtual = !updatedProgram.isVirtual;
        if (updatedProgram.isVirtual) updatedProgram.inPerson = false;
        break;
      case AppConstants.programModeInGym:
        updatedProgram.inGym = !updatedProgram.inGym;
        break;
      case AppConstants.programModeInPool:
        updatedProgram.inPool = !updatedProgram.inPool;
        break;
      case AppConstants.programModeInStudio:
        updatedProgram.inStudio = !updatedProgram.inStudio;
        break;
      case AppConstants.programModeIsOutdoors:
        updatedProgram.isOutdoors = !updatedProgram.isOutdoors;
        break;
      case AppConstants.programModeIsOnField:
        updatedProgram.isOnField = !updatedProgram.isOnField;
        break;
      case AppConstants.programModeIsIndoors:
        updatedProgram.isIndoors = !updatedProgram.isIndoors;
        break;
      case AppConstants.programModeHomeVisit:
        updatedProgram.homeVisit = !updatedProgram.homeVisit;
        break;
      case AppConstants.programModeOnCourt:
        updatedProgram.onCourt = !updatedProgram.onCourt;
        break;
    }
  }

  Program _onPersonalModeSelect(Program program) {
    program.capacity = 1;
    program.firstExperienceList = FirstExperienceList(feListType: FirstExperienceListType.personal);
    setState(() => _capacityController.text = "1");
    program.closeWhenBegins = true;
    return program;
  }

  Program _onGroupModeSelect(Program program) {
    program.capacity = null;
    program.firstExperienceList = FirstExperienceList(feListType: FirstExperienceListType.group);
    setState(() => _capacityController.text = "");
    program.closeWhenBegins = false;
    return program;
  }

  void _descriptionOnChange(String value) =>
      _programChange((updatedProgram) => updatedProgram.description = value);

  void _focusOnChange(String value) => _programChange((updatedProgram) =>
      updatedProgram.focus = value.split(",").map((element) => element.trim()).toList());

  void _checkIfProgramActiveOnTap() => checkIfProgramActive(context, widget.program);

  void _disclaimerOnChange(String value) =>
      _programChange((updatedProgram) => updatedProgram.disclaimer = value);

  void _welcomeMessageOnChange(String value) =>
      _programChange((updatedProgram) => updatedProgram.welcomeMessage = value);

  void _programChange(Function(Program) programChange) {
    Program updatedProgram = Program.fromMap(widget.program.toMap());
    programChange(updatedProgram);
    widget.onChangeProgram(updatedProgram);
  }
}
