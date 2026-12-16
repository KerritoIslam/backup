import 'package:flutter/material.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/goal/widgets/action_step/actionstep_form.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

class ActionStepDialogContent extends StatefulWidget {
  const ActionStepDialogContent({
    super.key,
    this.step,
    this.onDone,
    this.onDelete,
    this.selectableDays,
    required this.goal,
    required this.programView,
    this.program
  });
  
  final ActionStep? step;
  final Function? onDone;
  final List<int>? selectableDays;
  final Function(ActionStep step)? onDelete;
  final Goal? goal;
  final bool programView;
  final Program? program;

  @override
  State<ActionStepDialogContent> createState() =>
      _ActionStepDialogContentState();
}

class _ActionStepDialogContentState extends State<ActionStepDialogContent> {
  ActionStep _actionStep = ActionStep();
  bool get isEdit => widget.step != null;

  @override
  void initState() {
    _actionStep = widget.step ?? ActionStep(endDate: widget.goal?.endDate);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ActionStepForm(
                goal: widget.goal,
                step: _actionStep,
                selectableDays: widget.selectableDays,
                onChange: (step) => _actionStep = step,
                programView: widget.programView
              ),
            ),
          ),
          Row(
            children: [
              if (isEdit) ...[
                Expanded(
                  child: DeleteButton(
                    onTap: () {
                      widget.onDelete?.call(_actionStep);
                    },
                  ),
                ),
                sp.Space(),
              ],
              Expanded(
                child: SaveButton(
                  onTap: () => _onSaveTap()
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  void _onSaveTap() {
    String? errorMessage = _validate();
    if (errorMessage != null) {
      AppDialog.messageDialog(context, message: errorMessage);
    } else {
      if (_actionStep.startDate?.hasPassed ?? false) {
        AppDialog.twoButtonDialog(
          context,
          height: DialogPopUpHeight.largeMinus,
          fontSize: FontSize.xlarge,
          title: "${AppLanguage.warning}!",
          message: AppLanguage.editingActiveActionStepWarning,
          leftButtonColor: AppColors.mainAccent,
          leftButtonMessage: AppLanguage.save,
          onLeftClick: () => _completeSave(),
          rightButtonColor: AppColors.stopAccent,
          rightButtonMessage: AppLanguage.cancel,
          onRightClick: () {}
        );
      } else {
        _completeSave();
      }
    }
  }

  void _completeSave() {
    _actionStep.sets ??= 1;
    widget.onDone?.call(_actionStep);
    Navigator.pop(context);
  }

  String? _validate() {
    return _actionStep.validate(widget.goal!.startDate!, isEdit: isEdit);
  }
}
