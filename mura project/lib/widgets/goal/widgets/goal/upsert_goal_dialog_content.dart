import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/goal/widgets/action_step/actionstep_form.dart';
import 'package:mura/widgets/input_fields/dialog_date_chooser.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class UpsertGoalDialogContent extends StatefulWidget {
  final Goal? goal;
  final Function? onUpsert;
  final Function(Goal goal)? onDelete;
  final bool disabled;

  const UpsertGoalDialogContent({
    super.key,
    this.goal,
    this.onUpsert,
    this.onDelete,
    this.disabled = false,
  });

  @override
  State<UpsertGoalDialogContent> createState() =>
      _GoalDialogContentContentState();
}

class _GoalDialogContentContentState extends State<UpsertGoalDialogContent> {
  Goal _goal = Goal();
  final TextEditingController _goalTitleController = TextEditingController();
  ActionStep _firstActionStep = ActionStep();

  bool get isEdit => widget.goal != null;

  @override
  initState() {
    _goalTitleController.text = widget.goal?.title ?? "";
    _goal = widget.goal ?? Goal();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Padding(
        padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DialogInputField(
                      title: AppLanguage.goalTitleHint,
                      controller: _goalTitleController,
                      onChanged: (newTitle) => _goal.title = newTitle,
                      type: DialogInputType.string,
                      disabled: widget.disabled),
                  Space(),
                  Row(
                    children: [
                      Expanded(
                        child: DialogDateChooser(
                            promptText: AppLanguage.startDate,
                            value: _goal.startDate,
                            onSelected: (value) => setState(() {
                                  _goal.startDate = value;
                                  _firstActionStep.startDate = value;
                                }),
                            disabled: widget.disabled),
                      ),
                      Space(),
                      Expanded(
                        child: DialogDateChooser(
                            promptText: AppLanguage.endDate,
                            value: _goal.endDate,
                            onSelected: (value) => setState(() {
                                  _goal.endDate = value;
                                  _firstActionStep.endDate = value;
                                }),
                            disabled: widget.disabled),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isEdit) ...[
              Space(),
              Center(
                child: TextDisplay(
                  text: AppLanguage.firstActionStep,
                  fontWeight: FontWeight.bold,
                  fontSize: FontSize.xlarge,
                  fontColor: FontColor.darkest,
                ),
              ),
              Space(),
              ActionStepForm(
                step: _firstActionStep,
                goal: _goal,
                onChange: (ActionStep newStep) {
                  _firstActionStep = newStep;
                },
              ),
            ],
            Row(
              children: [
                if (isEdit) ...[
                  Expanded(child: DeleteButton(onTap: _handleDelete)),
                  Space()
                ],
                Expanded(
                    child: isEdit
                        ? BaseButton(
                            text: widget.disabled
                                ? AppLanguage.repeat
                                : AppLanguage.update,
                            onTap:
                                widget.disabled ? _handleRepeat : _handleSave)
                        : SaveButton(onTap: _handleSave)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleSave() {
    String? errorMessage = _validate();
    if (errorMessage != null) {
      AppMethods.showToast(context, message: errorMessage);
      return;
    }
    if (!isEdit) {
      _goal.addActionStep(_firstActionStep);
    } else {
      _fixActionStepDatesIfNotValid();
    }
    widget.onUpsert?.call(_goal);
    Navigator.pop(context);
  }

  void _handleDelete() {
    AppDialog.yesNoDialog(context, message: AppLanguage.deleteGoalWarning,
        onYesClick: () {
      if (isEdit && widget.onDelete != null) {
        widget.onDelete!(widget.goal!);
      }
      Navigator.pop(context);
    });
  }

  String? _validate() {
    DateTime other = DateTime.now();
    final today = DateTime(other.year, other.month, other.day);
    if (_goalTitleController.text.trim().isEmpty) return AppLanguage.titleError;
    if (_goal.startDate == null) return AppLanguage.noStartDateError;
    if (_goal.startDate!.isBefore(today) && !isEdit) {
      return AppLanguage.startHasPassedError;
    }
    if (_goal.endDate == null) return AppLanguage.noEndDateError;
    if (_goal.startDate!.compareTo(_goal.endDate!) == 1) {
      return AppLanguage.endIsImpossibleError;
    }
    return !isEdit ? _firstActionStep.validate(_goal.startDate!) : null;
  }

  void _fixActionStepDatesIfNotValid() {
    _goal.steps?.forEach((element) {
      if (element.startDate!.isBefore(_goal.startDate!)) {
        element.startDate = _goal.startDate;
      }
      if (element.endDate!.isAfter(_goal.endDate!)) {
        element.endDate = _goal.endDate;
      }
    });
  }

  _handleRepeat() {
    if (_goal.id != null) {
      _goal.resetDatesForRepeat();
      widget.onUpsert?.call(_goal);
      Navigator.pop(context);
    }
  }
}
