import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/action_step_bubble_tag.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

class ActionStepsTrayStreamBuilder extends StatefulWidget {
  const ActionStepsTrayStreamBuilder({
    super.key,
    required this.isTracking,
    required this.userId,
    required this.clearGoalsAndSteps,
    required this.addCurrentGoal,
    required this.previousPageProgram,
    required this.todaysSteps,
    required this.addSteps,
    required this.program,
    required this.currentDay,
    required this.onSelectActionStep,
    required this.markStepDone,
    required this.updateActionStep,
    required this.participants,
    required this.isDark,
    this.showCompletedMessage = false,
  });
  final bool isTracking;
  final bool isDark;
  final String userId;
  final VoidCallback clearGoalsAndSteps;
  final Function(Goal) addCurrentGoal;
  final bool previousPageProgram;
  final List<ActionStep> todaysSteps;
  final Function(Iterable<ActionStep>) addSteps;
  final Program? program;
  final DateTime currentDay;
  final Function(ActionStep) onSelectActionStep;
  final Function(int?, int?) markStepDone;
  final Function(int, int, ActionStep) updateActionStep;
  final List participants;
  final bool showCompletedMessage;

  @override
  State<ActionStepsTrayStreamBuilder> createState() =>
      _ActionStepsTrayStreamBuilderState();
}

class _ActionStepsTrayStreamBuilderState
    extends State<ActionStepsTrayStreamBuilder> {
  late List<ActionStep> _todaysSteps;
  late bool _userIsCreatorOrSg;
  late Database database;
  late TrackModel trackModel;
  final Map<String, dynamic> _actionStepsHash = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    database = Database(userId: widget.userId);
    //- ⁠for both author and client, they see only AS of the P-T they’re in.
    if (widget.program == null || widget.userId != widget.program!.author) {
      _fetchProgramActionSteps(database);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<ActionStep> currentSteps = [];
    List<ActionStep> stepsWithNoDevider = [];
    UserModel userModel = UserModel.of(context);
    trackModel = TrackModel.of(context);
    _todaysSteps = widget.todaysSteps;
    _userIsCreatorOrSg = widget.program?.author == userModel.userId ||
        (widget.participants
            .where((e) => e.isSpecialGuest && e.userId == userModel.userId)
            .isNotEmpty);
    bool ownerOrSgProgram = widget.program != null &&
        _userIsCreatorOrSg &&
        widget.program!.goal != null;
    return !ownerOrSgProgram && loading
        ? Center(child: CircularProgressIndicator())
        : DatabaseWidget(
            databaseCall: database.getUserGoalsStream(userId: widget.userId),
            downloadMethod: DownloadMethod.stream,
            pageGenerator: (Map<String, dynamic> rawData) {
              widget.clearGoalsAndSteps();
              final List goalList = rawData[AppConstants.goals] ?? [];
              goalList.sort((a, b) {
                bool aHasProgramId = a[AppConstants.programId] != null;
                bool bHasProgramId = b[AppConstants.programId] != null;
                if (aHasProgramId && !bHasProgramId) {
                  return 1; // a comes after b
                } else if (!aHasProgramId && bHasProgramId) {
                  return -1; // a comes before b
                } else {
                  return 0; // no change in order
                }
              });
              // Ensure that the previous AS for a week in HP-T/S-T only includes non-program AS
              if (widget.program == null &&
                  DateTime.now().day != widget.currentDay.day) {
                goalList.removeWhere((a) => a[AppConstants.programId] != null);
              }
              if (goalList.isEmpty) return Container();
              // Owner and SG can see action steps for the program
              if (ownerOrSgProgram) {
                currentSteps.addAll(widget.program!.goal!.steps!
                    .where((e) => e.scheduledXDay(widget.currentDay))
                    .toList());
                stepsWithNoDevider = currentSteps;
                widget.addSteps(currentSteps);
                for (var element in goalList) {
                  Goal currentGoal = Goal.fromMap(element);
                  widget.addCurrentGoal(currentGoal);
                }
              } else {
                for (int i = 0; i < goalList.length; i++) {
                  int index = 0;
                  widget.clearGoalsAndSteps();
                  final goal = goalList[i];
                  if (goal.isNotEmpty) {
                    Goal currentGoal = Goal.fromMap(goal);
                    currentGoal.goalIndex = index;
                    index++;
                    widget.addCurrentGoal(currentGoal);
                    List<dynamic> stepsMap =
                        (goal[AppConstants.steps] ?? []) as List;
                    List<ActionStep> steps = List.generate(stepsMap.length,
                        (index) => ActionStep.fromMap(stepsMap[index]));
                    if (goal[AppConstants.programId] != null) {
                      steps =
                          _actionStepsHash[goal[AppConstants.programId]] ?? [];
                    }
                    for (int x = 0; x < steps.length; x++) {
                      steps[x].goalIndex = index;
                      steps[x].stepIndex = x;
                    }
                    final filteredSteps = steps.where((element) =>
                        widget.previousPageProgram
                            ? currentGoal.programId == widget.program?.id &&
                                element.scheduledXDay(widget.currentDay)
                            : element.scheduledXDay(widget.currentDay));
                    currentSteps.addAll(filteredSteps);
                    stepsWithNoDevider.addAll(filteredSteps);
                    if (filteredSteps.isNotEmpty) {
                      currentSteps.add(ActionStep(id: "divider"));
                    }
                    widget.addSteps(currentSteps);
                  }
                }
              }
              Set<String> uniqueIds =
                  currentSteps.map((step) => step.id!).toSet();

              _todaysSteps = currentSteps
                  .where((step) =>
                      step.id == "divider" || uniqueIds.remove(step.id))
                  .toList();
              if (_todaysSteps.isNotEmpty &&
                  _todaysSteps.last.id == "divider") {
                _todaysSteps.removeLast();
              }
              updateGoalIndices(_todaysSteps);
              return ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.SLIM_MARGIN,
                  ),
                  itemCount: _todaysSteps.length,
                  itemBuilder: (context, index) {
                    final currentAStep = _todaysSteps[index];
                    if (currentAStep.id == "divider") {
                      if (index == _todaysSteps.length - 1) {
                        return const SizedBox();
                      }
                      return Padding(
                        padding: EdgeInsets.only(
                            bottom: Dimensions.SLIM_MARGIN,
                            right: Dimensions.SLIM_MARGIN,
                            left: Dimensions.SLIM_MARGIN),
                        child: Divider(
                            color: !widget.isDark
                                ? AppColors.darkBlue
                                : AppColors.white,
                            thickness: 2.0),
                      );
                    }
                    final bool wasCompleted =
                        currentAStep.wasDoneOnXDay(widget.currentDay);
                    return Padding(
                        padding: EdgeInsets.only(
                            top: index == 0 ? Dimensions.XLARGE_SPACE : 0,
                            bottom: Dimensions.SLIM_MARGIN),
                        child: GestureDetector(
                          onTap: wasCompleted
                              ? null
                              : () => _selectActionStep(index),
                          onDoubleTap: () async {
                            if (widget.isTracking) {
                              AppMethods.showToast(context,
                                  message: AppLanguage.asTracking);
                            } else if (_userIsCreatorOrSg) {
                              _creatorDoubleTapWarning();
                            } else {
                              _markStepCompleted(currentAStep);
                            }
                          },
                          child: ActionStepBubbleTag(
                            completed: wasCompleted,
                            step: currentAStep,
                            calendarView: false,
                            active:
                                trackModel.selectedStep?.id == currentAStep.id,
                            isTracking: widget.isTracking,
                          ),
                        ));
                  });
            });
  }

  void _selectActionStep(int index) {
    if (!_todaysSteps[index].wasDoneToday) {
      trackModel.clearTrack();
      widget.onSelectActionStep(_todaysSteps[index]);
    }
  }

  void _markStepCompleted(ActionStep tappedStep) async {
    tappedStep.markDoneXday(context,
        xday: widget.currentDay, showMessage: false);
    final bool isCompleted = tappedStep.wasDoneOnXDay(widget.currentDay);
    if (isCompleted && trackModel.selectedStep?.id == tappedStep.id) {
      trackModel.clearTrack();
      widget.onSelectActionStep(tappedStep);
    }
    if (tappedStep.stepIndex != null && tappedStep.goalIndex != null) {
      int goalIndex = tappedStep.goalIndex!;
      widget.updateActionStep(goalIndex, tappedStep.stepIndex!, tappedStep);
      widget.clearGoalsAndSteps();
      widget.markStepDone(goalIndex, tappedStep.stepIndex);
    }
  }

  void updateGoalIndices(List<ActionStep> steps) {
    // Extract unique goal indices and sort them
    var uniqueGoalIndices = steps
        .map((step) => step.goalIndex)
        .where((goalIndex) => goalIndex != null) // Filter out null values
        .cast<int>() // Cast to int to ensure type safety
        .toSet()
        .toList()
      ..sort();

    // Create a mapping from original goal indices to new goal indices starting from 0
    var goalIndexMapping = {
      for (var i = 0; i < uniqueGoalIndices.length; i++) uniqueGoalIndices[i]: i
    };

    // Update each ActionStep with the new goal indices
    for (var step in steps) {
      step.goalIndex = goalIndexMapping[step.goalIndex];
    }
  }

  void _creatorDoubleTapWarning() => AppDialog.messageDialog(context,
      message: AppLanguage.progSpecDubTapASInTrackWarning);

  _fetchProgramActionSteps(Database database) async {
    final goals = await database.downloadUserGoals(userId: widget.userId);
    final List goalsList = goals[AppConstants.goals];

    for (Map<String, dynamic> goalMap in goalsList) {
      final Goal goal = Goal.fromMap(goalMap);
      if (goal.programId != null) {
        final snapshot = await database.downloadProgram(goal.programId!);
        if (snapshot.data() != null) {
          Program goalProgram =
              Program.fromMap(snapshot.data() as Map<String, dynamic>);
          Goal programGoal = goalProgram.goal!;
          programGoal.programId = goal.programId!;
          programGoal.programJoinedDate = goal.programJoinedDate;
          // Change start date of goal and any action steps that already began
          if (programGoal.startDate != null && goal.programJoinedDate != null) {
            if (programGoal.startDate!.isBefore(goal.programJoinedDate!)) {
              programGoal.startDate = goal.programJoinedDate!;
            }
            for (ActionStep step in programGoal.steps ?? []) {
              if (step.startDate!.isBefore(goal.programJoinedDate!)) {
                step.startDate = goal.programJoinedDate!;
              }
            }
            //- ⁠for author HP-T/S-T, they don’t see AS of programs they created
            if (goalProgram.author != widget.userId) {
              setState(() {
                _actionStepsHash[goal.programId!] = programGoal.steps;
              });
            }
          }
        }
      }
    }
    widget.markStepDone(null, null);
    setState(() {
      loading = false;
    });
  }
}
