import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/notification/actions/action_methods/program/go_to_program.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'shared_methods/write_info_to_chat.dart';
import 'shared_methods/get_program.dart';

void clientApproveProgramPlan(BuildContext context, Map<String, dynamic>? actionArguments, MuraNotification notification) async {
  AppDialog.twoButtonDialog(
    context, 
    message: AppLanguage.confirmAcceptPlan, 
    leftButtonColor: AppColors.feintDark, 
    leftButtonMessage: AppLanguage.reviewPlan, 
    onLeftClick: () => goToProgram(context, actionArguments),
    rightButtonColor: AppColors.mainAccent, 
    rightButtonMessage: AppLanguage.yesAccept, 
    onRightClick: () => _approvePlan(context, actionArguments, notification), 
  );
}

void _approvePlan(BuildContext context, Map<String, dynamic>? actionArguments, MuraNotification notification) async {
  UserModel userModel = UserModel.of(context);
  Database database = Database();
  if (await _userHasMaxGoals(context, database, userModel)) {
    _showTooManyGoalsWarning(context);
  } else {
    final success = await _runApprovalActions(actionArguments, database, userModel, notification);
    if(success) AppMethods.showToast(context, message: AppLanguage.planApprovedToastMessage);
  }
}

Future<bool> _userHasMaxGoals(context, database, userModel) async {
  List userGoalsList = await _getUserGoals(context, database, userModel);
  return userGoalsList.length >= AppConstants.maxGoals;
}

Future<List> _getUserGoals(context, database, userModel) async {
  // Check that user has less than max goals
  DocumentSnapshot goalSnap = await database.downloadUserGoals(userId: userModel.userId);
  Map<String, dynamic> rawGoalData = DatabaseCleaningMethods.purifyDatabaseSnapshot(goalSnap);
  return rawGoalData[AppConstants.goals].map((goal) => Goal.fromMap(goal)).toList();
}

void _showTooManyGoalsWarning(context) => 
  AppDialog.messageDialog(context, message: AppLanguage.tooManyGoalsToAcceptAgendaWarning);

Future<bool> _runApprovalActions(Map<String, dynamic>? actionArguments, Database database, UserModel userModel, MuraNotification notification) async {
  if (actionArguments?.containsKey(AppConstants.programId) ?? false) {
      String programId = actionArguments![AppConstants.programId];
      Program program = await getProgram(programId, database);
      program.id = programId;
      await _addGoalToUsersProfile(program, database, userModel);
      await _markProgramStageAndWriteToChat(program, database);
      await database.updateAuthorsNumServed(authorId: program.author, clientId: userModel.userId);
      await _changeNotificationStatus(userModel.userId, notification);
      return true;
    }
    return false;
}

Future _markProgramStageAndWriteToChat(Program program, Database database) async {
  program.personalProgramStage = PersonalProgramStage.planAccepted;
  await writeInfoMessageToProgramChat(program, database, AppLanguage.personalProgPlanApprovedInfoMessage);
  await database.updateProgram(program.id!, program.toMap());
}

Future<void> _addGoalToUsersProfile(Program program, Database database, UserModel userModel) async {
  Goal programGoalReference = Goal(programId: program.id, programJoinedDate: TimeStamp.now());
  await database.uploadNewGoal(programGoalReference.toMap(), goalUserId: userModel.userId,);
}

Future<void> _changeNotificationStatus(String userId, MuraNotification notification) async {
  final database = Database(userId: userId);
  notification.isResolved = true;
  notification.acceptDeclineStatus = NotificationAcceptDeclineStatus.accepted;
  await database.updateUserNotification(notification.toMap());
}