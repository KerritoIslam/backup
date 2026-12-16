import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/goal/widgets/action_step/action_card.dart';
import 'package:mura/widgets/goal/widgets/action_step/actionstep_spu.dart';
import 'package:mura/widgets/goal/widgets/action_step/add_new_action_step.dart';
import 'package:mura/widgets/goal/widgets/goal/goal_card.dart';
import 'package:mura/widgets/goal/widgets/goal/goal_spu.dart';

import '../../../dialogs/program_agenda_pu.dart';

class GoalView extends StatefulWidget {
  const GoalView(
    this.goal, {
    super.key,
    this.index,
    this.upsert,
    required this.hasAccess,
    this.editTitleOnly = false,
    this.onGoalTitleChange,
    this.selectableDays,
    this.profileView = false,
    required this.programView,
    required this.groupProgram,
    this.program,
    this.currentUsersInfo,
  });

  final Function? upsert;
  final bool hasAccess;
  final int? index;
  final Goal goal;
  final bool editTitleOnly;
  final Function(String)? onGoalTitleChange;
  final List<int>? selectableDays;
  final bool profileView;
  final bool programView;
  final bool groupProgram;
  final Program? program;
  final UserInfo? currentUsersInfo;

  @override
  State<GoalView> createState() => _GoalViewState();
}

class _GoalViewState extends State<GoalView> {
  int expandedIndex = -1;
  double goalCardHeight = 40;
  double goalSpacing = 10;
  double actionCardHeight = 30;
  int? tappedActionIndex;
  double actionSpacing = 1;
  bool isExpanded = false;
  Curve expansionCurve = Curves.fastOutSlowIn;
  bool _titleFieldEnabled = false;
  late final TextEditingController _titleController;
  late final FocusNode _focusNode;
  late UserModel userModel;
  late Database database;

  @override
  void initState() {
    _titleController = TextEditingController();
    _focusNode = FocusNode();
    _titleController.text = widget.goal.title ?? "";
    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    double totalHeightGoal = goalCardHeight + (goalSpacing * 2);
    double totalHeightAction = actionCardHeight + (actionSpacing * 2);
    Goal goal = widget.goal;
    List<ActionStep>? steps = goal.steps;
    int nSteps = (steps?.length ?? 0);
    // Don't add the additional add action step card if the user doesn't have access
    int nSubCards = widget.upsert == null || nSteps >= AppConstants.maxAS || !widget.hasAccess
        ? nSteps
        : nSteps + 1;

    return AnimatedContainer(
      duration: Durations.long2,
      curve: expansionCurve,
      height: !isExpanded ? totalHeightGoal : totalHeightGoal + (totalHeightAction * nSubCards) + (tappedActionIndex != null ? actionCardNoteHeight(steps![tappedActionIndex!].note) : 0),
      child: Stack(
        children: [
          ...List<Widget>.generate(
            nSubCards,
            (index) {
              final totalHeightActionModified = index > (tappedActionIndex ?? double.infinity)
                  ? totalHeightAction + (steps == null ? 0 : actionCardNoteHeight(steps[tappedActionIndex!].note))
                  : totalHeightAction;

              final goalSpacingModified = index > (tappedActionIndex ?? double.infinity)
                  ? goalSpacing + (steps == null ? 0 : actionCardNoteHeight(steps[tappedActionIndex!].note))
                  : goalSpacing;
              return AnimatedPositioned(
                  duration: Durations.long2,
                  curve: expansionCurve,
                  left: 0,
                  right: 0,
                  top: !isExpanded
                      ? goalSpacingModified
                      : index > 0
                          ? totalHeightGoal + (totalHeightActionModified * index) - 3
                          : totalHeightGoal - 3,
                  child: _actionStepCard(
                      index: index, nSubCards: nSubCards, steps: steps, nSteps: nSteps));
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: goal.programId != null
                ? DatabaseWidget(
                    databaseCall: database.downloadProgram(goal.programId!),
                    downloadMethod: DownloadMethod.future,
                    showLoading: false,
                    pageGenerator: (Map<String, dynamic> rawData) => _goalCard(goal, program: rawData.isEmpty ? null : Program.fromMap(rawData)))
                : _goalCard(goal),
          )
        ],
      ),
    );
  }

  Widget _actionStepCard({
    required int index,
    required int nSubCards,
    required List<ActionStep>? steps,
    required int nSteps,
  }) {
    if (index == nSubCards - 1 && nSteps != nSubCards && widget.hasAccess) {
      if ((widget.goal.programId == null || !widget.profileView) &&
          (steps == null || steps.length < AppConstants.maxAS)) {
        return _addActionStep();
      } else {
        return Container();
      }
    } else {
      return _actionCard(
        steps![index],
        index,
        hasAccess: widget.hasAccess,
      );
    }
  }

  Widget _goalCard(Goal goal, {Program? program}) {
    // Goal AS are viewable if not private and not program or viewer is profile owner or
    //   viewer is program goal creator or participant
    bool expandable = (program == null)
      ? (widget.hasAccess || goal.programId == null)
      : (program.author == userModel.userId ||
      program.participantIds.contains(userModel.userId));
    return GoalCard(
        onTap: () {
          if (expandable) {
            setState(() {
              isExpanded = !isExpanded;
            });
          } else {
            _agendaOnTap(program!);
          }
        },
        hasAccess: widget.hasAccess,
        editTitleOnly: widget.editTitleOnly,
        onGoalTitleChange: widget.onGoalTitleChange,
        height: goalCardHeight,
        goal: goal,
        profileView: widget.profileView,
        editOnTap: () {
          if (!widget.editTitleOnly) {
            if (goal.hasEnded) {
              goalAddEditSlidingPopUp(context,
                  title: AppLanguage.currentGoal,
                  goal: goal,
                  upsert: (Goal goal) {
                    AppMethods.showToast(context, message: AppLanguage.goalRepeatMessage);
                    widget.upsert?.call(widget.index, goal, true);
                  },
                  onDelete: _deleteGoal,
                  disabled: true);
            } else {
              goalAddEditSlidingPopUp(
                context,
                title: AppLanguage.currentGoal,
                goal: goal,
                upsert: (Goal goal) =>
                    widget.upsert?.call(widget.index, goal, true),
                onDelete: _deleteGoal,
              );
            }
          } else {
            setState(() {
              _titleFieldEnabled = !_titleFieldEnabled;
            });
            _focusNode.requestFocus();
            _titleController.selection = TextSelection.fromPosition(
              TextPosition(offset: _titleController.text.length),
            );
          }
        },
        titleFieldEnabled: _titleFieldEnabled,
        controller: _titleController,
        focusNode: _focusNode);
  }

  _actionCard(ActionStep actionStep, int index, {required bool hasAccess}) {
    return ActionCard(
      onExpandAS: () {
        setState(() {
          tappedActionIndex = tappedActionIndex == null ? index : null;
        });
      },
      showNote: index == tappedActionIndex,
      actionCardHeight: actionCardHeight + (index == tappedActionIndex ? actionCardNoteHeight(actionStep.note) : 0),
      hasAccess: hasAccess,
      actionStep: actionStep,
      isProgramGoalStep: widget.goal.programId != null,
      profileView: widget.profileView,
      onTapEdit: () {
        !hasAccess
            ? null
            : actionStepAddEditPopUp(
                context,
                title: widget.programView
                    ? widget.groupProgram
                        ? AppLanguage.programAS
                        : AppLanguage.clientsAS
                    : AppLanguage.currentActionStep,
                actionStep: actionStep,
                programView: widget.programView,
                goal: widget.goal,
                index: index,
                selectableDays: widget.selectableDays,
                upsert: (Goal goal) => widget.upsert?.call(widget.index, goal, true),
                program: widget.program,
              );
      },
    );
  }

  _addActionStep() {
    ActionStep newStep = ActionStep(
      days: [],
      frequency: widget.program?.frequency,
      monthlyOccurrenceType: widget.program?.occurrences!.monthlyOccurrenceType
    );
    return (widget.goal.hasEnded)
        ? Container()
        : AddNewActionStep(
      actionCardHeight: actionCardHeight,
      onTap: () => actionStepAddEditPopUp(
        context,
        title: widget.programView
            ? widget.groupProgram
                ? AppLanguage.programAS
                : AppLanguage.clientsAS
            : AppLanguage.newActionStep,
        programView: widget.programView,
        goal: widget.goal,
        selectableDays: widget.selectableDays,
        upsert: (Goal goal) => widget.upsert?.call(widget.index, goal, true),
        program: widget.program,
        actionStep: widget.programView ? newStep : null,
        newStep: true,
      ),
          );

  }

  Future<void> _deleteGoal(Goal? goal) async {
    if (goal?.id != null) {
      await database.deleteGoal(goal!.id!);
    }
  }

  void _agendaOnTap(Program program) =>
      programAgendaSlidingPopUp(context, program: program);

  double actionCardNoteHeight(String? note){
    if(note == null) return 0;
    return note.length > 30 ? 40 : 15;
  }
}
