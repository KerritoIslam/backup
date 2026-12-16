import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/goals_tab_content/widgets/calendar/widgets/main_calendar.dart';
import 'package:mura/widgets/loading_indicator.dart';

class Calendar extends StatelessWidget {
  const Calendar(
      {super.key,
      required this.calenderNotifier,
      required this.scrollController,
      required this.userInfo,
      required this.goalList,
      required this.deletedGoalList,
      required this.completedGoalList,});

  final ValueNotifier<CalenderNotifierObject> calenderNotifier;
  final ScrollController scrollController;
  final UserInfo userInfo;
  final List<Goal> goalList;
  final List<Goal> deletedGoalList;
  final List<Goal> completedGoalList;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return FutureBuilder<GoalActionList>(
      future: _downloadActionSteps(userModel.userId, database),
      builder: (context, snapshot) {
        if (snapshot.data == null) return LoadingIndicator();

        GoalActionList goalActionList = snapshot.data!;

        return MainCalendar(
          calenderNotifier: calenderNotifier,
          scrollController: scrollController,
          userInfo: userInfo,
          goalActionList: goalActionList);
    });
  }

  Future<GoalActionList> _downloadActionSteps(String userId, Database database) async {
    GoalActionList goalActionList = GoalActionList(allGoals: [], allActionSteps: []);
    if (goalList.isNotEmpty) {
      await _addActionStepsFromGoalMap(
        goalList: goalList,
        goalActionList: goalActionList,
        userId: userId,
        database: database,
        isCompleteDelete: false);
    }
    if (completedGoalList.isNotEmpty) {
      await _addActionStepsFromGoalMap(
        goalList: completedGoalList,
        goalActionList: goalActionList,
        userId: userId,
        database: database);
    }
    if (deletedGoalList.isNotEmpty) {
      await _addActionStepsFromGoalMap(
        goalList: deletedGoalList,
        goalActionList: goalActionList,
        userId: userId,
        database: database);
    }
    return goalActionList;
  }

  Future<void> _addActionStepsFromGoalMap(
    {required List<Goal> goalList,
    required GoalActionList goalActionList,
    required String userId,
    required Database database,
    isCompleteDelete = true}) async {
    for (int goalIndex = 0; goalIndex < goalList.length; goalIndex++) {
      Goal currentGoal = goalList.elementAt(goalIndex);
      
      currentGoal.goalIndex = goalIndex;
      if (isCompleteDelete) {
        currentGoal.calendarDeleted = true;
      }
      //This check is necessary for when a user is viewing another user's calendar
      //  The user cannot see action steps of a program they are not a participant in
      bool userHasAccessToAS = true;
      if (!userInfo.motivatorsList!.contains(userId)) {
        if (currentGoal.programId != null) {
          DocumentSnapshot programFuture = await database.downloadProgram(currentGoal.programId!);
          if (programFuture.data() != null) {
            Program goalProgram = Program.fromMap(programFuture.data() as Map<String, dynamic>);
            userHasAccessToAS = goalProgram.author == userId ||
            goalProgram.participantIds.contains(userId);
          }
        }
      }
      if (userHasAccessToAS) {
        goalActionList.allGoals.add(currentGoal);
        List<ActionStep> steps = currentGoal.steps ?? [];
        for (int x = 0; x < steps.length; x++) {
          steps[x].goalIndex = goalIndex;
          steps[x].stepIndex = x;
          if (isCompleteDelete) {
            steps[x].calendarCompletedDeleted = true;
            if (currentGoal.deletedDate != null) {
              steps[x].deletedDate = currentGoal.deletedDate;
            }
            if (currentGoal.goalCompletedDate != null) {
              steps[x].goalCompletedDate = currentGoal.goalCompletedDate;
            }
          }
        }
        goalActionList.allActionSteps.addAll(steps);
      }
    }
  }
}