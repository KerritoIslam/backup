import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/unit.dart';
import 'package:mura/screens/seek/widgets/intensity_selectors.dart';
import 'package:mura/widgets/input_fields/dialog_date_chooser.dart';
import 'package:mura/widgets/input_fields/dialog_days_of_the_week_chooser.dart';
import 'package:mura/widgets/input_fields/dialog_dropdown.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/space.dart' as sp;

class ActionStepForm extends StatefulWidget {
  const ActionStepForm({
    super.key,
    this.step,
    this.selectableDays,
    this.goal,
    required this.onChange,
    this.programView = false,
    this.disabled = false,
  });

  final ActionStep? step;
  final List<int>? selectableDays;
  final Goal? goal;
  final void Function(ActionStep) onChange;
  final bool programView;
  final bool disabled;

  @override
  State<ActionStepForm> createState() => _ActionStepFormState();
}

class _ActionStepFormState extends State<ActionStepForm> {
  ActionStep _actionStep = ActionStep();
  late TextEditingController actionController;
  late TextEditingController amountController;
  late TextEditingController setsController;
  bool actionStepDisabled = false;
  late TextEditingController noteController;

  @override
  initState() {
    _checkDisabled();
    _refreshActionStep;
    actionController = TextEditingController(text: _actionStep.action ?? "");
    amountController = TextEditingController(text: _actionStep.amount?.toString() ?? "");
    setsController = TextEditingController(text: _actionStep.sets?.toString() ?? "");
    noteController = TextEditingController(text: _actionStep.note?.toString() ?? "");
    super.initState();
  }

  @override
  dispose(){
    actionController.dispose();
    amountController.dispose();
    setsController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ...removed debug print...
    _refreshActionStep;
    List<Frequency> frequencies = Frequency.weeklyToMonthly;
    if(!frequencies.contains(_actionStep.frequency) && _actionStep.frequency != null) frequencies.add(_actionStep.frequency!);
    if (widget.programView) {
      frequencies = Frequency.allFrequencies;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              flex: 3,
              child: DialogInputField(
                title: AppLanguage.action,
                controller: actionController,
                onChanged: (value) => setState(() {
                  _actionStep.action = value;
                  widget.onChange(_actionStep);
                }),
                type: DialogInputType.string,
                  textMaxLength: AppConstants.actionStepTitleCharacterLimit,
                  disabled: actionStepDisabled
              ),
            ),
            sp.Space(),
            Expanded(
              flex: 2,
              child: DialogDropdown(
                hint: AppLanguage.frequency,
                labels: frequencies.map((freq) => freq.displayNameWithMonthlyOccurrence(_actionStep.monthlyOccurrenceType)).toList(),
                values: frequencies.map((freq) => freq.getConstant ?? "").toList(),
                onChanged: (value) => setState(() {
                  _actionStep.frequency = Frequency.getFromConstant(value);
                  widget.onChange(_actionStep);
                }),
                value: widget.programView && _actionStep.frequency == null 
                  ? Frequency(frequencyType: FrequencyType.weekly).getConstant
                  : _actionStep.frequency?.getConstant,
                  disabled: actionStepDisabled || widget.programView
              ),
            ),
          ],
        ),
        sp.Space(),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DialogDropdown(
                hint: AppLanguage.unit,
                values: ActionStep.actionStepAvailableUnits
                  .map((v) => Unit(unit: v).getConstant)
                  .toList(),
                labels: ActionStep.actionStepAvailableUnits
                  .map((v) {
                    if (v == UnitType.amount) {
                      return AppLanguage.noUnit;
                    }
                    Unit unit = Unit(unit: v);
                    return "${unit.getConstant.capitalized} (${unit.unitShort})";
                  })
                  .toList(),
                onChanged: (value) => setState(() {
                  _actionStep.unit = value == null
                    ? null
                    : Unit(unit: Unit.getUnitFromConstant(value));
                  widget.onChange(_actionStep);
                }),
                value: _actionStep.unit?.getConstant,
                disabled: actionStepDisabled,
              ),
            ),
            sp.Space(spacing: sp.Spacing.small,),
            Expanded(
              flex: 2,
              child: DialogInputField(
                title: AppLanguage.amount,
                controller: amountController,
                onChanged: (value) => setState(() {
                  _actionStep.amount = double.tryParse(value);
                  widget.onChange(_actionStep);
                }),
                type: DialogInputType.double,
                digitsBeforeDecimalLimit: 4,
                disabled: actionStepDisabled,
              ),
            ),
            sp.Space(spacing: sp.Spacing.small,),
            Expanded(
              flex: 1,
              child: DialogInputField(
                title: AppLanguage.sets,
                controller: setsController,
                onChanged: (value) => setState(() {
                  _actionStep.sets = int.tryParse(value);
                  widget.onChange(_actionStep);
                }),
                type: DialogInputType.int,
                intDigitLimit: 2,
                  disabled: actionStepDisabled,
              )
            ),
          ],
        ),
        sp.Space(),
        IntensitySelectors(
          onTapLowIntensityFilter: () => _intensityGaugeOnTap(Intensity.easy),
          lowIntensitySelected: _actionStep.lowIntensity,
          onTapMidIntensityFilter: () => _intensityGaugeOnTap(Intensity.medium),
          midIntensitySelected: _actionStep.midIntensity,
          onTapHighIntensityFilter: () =>
              _intensityGaugeOnTap(Intensity.intense),
          highIntensitySelected: _actionStep.highIntensity,
          iconSize: MediaQuery.of(context).size.height * .04,
          actionStepView: true,
          disabled: actionStepDisabled,

        ),
        sp.Space(),
        Center(
          child: DialogDaysOfTheWeekChooser(
            onTap: (index) => setState(() {
              if (_actionStep.days == null) {
                _actionStep.days = [index];
                return;
              }
              _actionStep.days!.contains(index)
                  ? _actionStep.days!.remove(index)
                  : _actionStep.days!.add(index);
              widget.onChange(_actionStep);
            }),
            days: _actionStep.days ?? [],
            selectableDays: widget.selectableDays,
            disabled: actionStepDisabled,
          ),
        ),
        sp.Space(),
        Row(
          children: [
            Expanded(
              child: DialogDateChooser(
                onSelected: (value) => setState(() {
                  _actionStep.startDate = value;
                  if (!widget.programView ||
                      _actionStep.monthlyOccurrenceType == null) {
                    _actionStep.monthlyOccurrenceType =
                        value.monthlyOccurrenceType;
                  }
                  widget.onChange(_actionStep);
                }),
                value: _actionStep.startDate,
                promptText: AppLanguage.startDate,
                firstAvailableDate: _firstAvailableDate,
                lastAvailableDate:
                    widget.goal?.endDate,
                disabled: actionStepDisabled,
              ),
            ),
            sp.Space(),
            Expanded(
              child: DialogDateChooser(
                onSelected: (value) => setState(() {
                  _actionStep.endDate = value;
                }),
                value: _actionStep.endDate,
                promptText: AppLanguage.endDate,
                firstAvailableDate:
                    widget.goal?.startDate,
                lastAvailableDate:
                    widget.goal?.endDate,
                disabled: actionStepDisabled,
              ),
            ),
          ],
        ),
        sp.Space(),
        DialogInputField(
          controller: noteController, 
          type: DialogInputType.string, 
          textInputAction: TextInputAction.done,
          multiline: true, 
          onChanged: (value){
            _actionStep.note = value;
            widget.onChange(_actionStep);
          },
          maxLines: 2, 
          inputFormatters: [
            LengthLimitingTextInputFormatter(AppConstants.maxASNoteLength),
          ],
          title: widget.programView ? AppLanguage.noteToClient : AppLanguage.noteToSelf,
          disabled: actionStepDisabled,
        )
      ],
    );
  }

  void get _refreshActionStep {
    _actionStep = widget.step ??
      ActionStep(
        startDate: widget.goal?.startDate,
        endDate: widget.goal?.endDate,
      );
    if (widget.programView && _actionStep.frequency == null) {
      _actionStep.frequency = Frequency(frequencyType: FrequencyType.weekly);
    }
  }

  void _intensityGaugeOnTap(Intensity intensity) {
    bool isTrue = false;
    switch (intensity) {
      case Intensity.easy:
        setState(() => _actionStep.lowIntensity = !_actionStep.lowIntensity);
        if (_actionStep.lowIntensity) {
          isTrue = true;
        }
        break;
      case Intensity.medium:
        setState(() => _actionStep.midIntensity = !_actionStep.midIntensity);
        if (_actionStep.midIntensity) {
          isTrue = true;
        }
        break;
      case Intensity.intense:
        setState(() => _actionStep.highIntensity = !_actionStep.highIntensity);
        if (_actionStep.highIntensity) {
          isTrue = true;
        }
        break;
    }
    if (isTrue) {
      _showIntensityToast(intensity);
    }
  }

  void _showIntensityToast(Intensity intensity) => 
    AppMethods.showToast(
      context,
      message: AppLanguage.intensityGaugeSelected(intensity),
    );

  DateTime get _firstAvailableDate {
    if (widget.goal != null && widget.goal!.startDate != null
      && widget.goal!.startDate!.isAfter(DateTime.now())) {
      return widget.goal!.startDate!;
    } else {
      return DateTime.now();
    }
  }

  void _checkDisabled() {
    if (widget.step!.hasEnded()) {
      setState(() {
        actionStepDisabled = true;
      });
    }
  }
}
