import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/notification/actions/action_methods/program/go_to_program.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'shared_methods/write_info_to_chat.dart';
import 'shared_methods/get_program.dart';

void clientDeclineProgramPlan(BuildContext context, Map<String, dynamic>? actionArguments, MuraNotification notification) async {
  final userId = UserModel.of(context).userId;
  _showConfirmationPopup(context, actionArguments, userId, notification);
}

void _showConfirmationPopup(context, Map<String, dynamic>? actionArguments, String userId, MuraNotification notification) {
  AppDialog.twoButtonDialog(
    context,
    leftButtonMessage: AppLanguage.yesDecline, 
    onLeftClick: () => _confirmDeclineAction(context, actionArguments, userId, notification), 
    rightButtonMessage: AppLanguage.reviewPlan, 
    onRightClick: () => _reviewPlanAgainAction(context, actionArguments),
    message: AppLanguage.planDeclineConfirmationMessage, 
    leftButtonColor: AppColors.stopAccent,
    rightButtonColor: AppColors.mainAccent, 
  );
}

void _confirmDeclineAction(BuildContext context, Map<String, dynamic>? actionArguments, String userId, MuraNotification notification) async {
  Database database = Database();
  if (actionArguments?.containsKey(AppConstants.programId) ?? false) {
    String programId = actionArguments![AppConstants.programId];
    await getProgram(programId, database).then((program) {
      program.personalProgramStage = PersonalProgramStage.planDeclined;
      writeInfoMessageToProgramChat(program, database, AppLanguage.personalProgPlanDeclinedInfoMessage);
      _changeNotificationStatus(userId, notification);
      database.updateProgram(programId, program.toMap());
      AppMethods.showToast(context, message: AppLanguage.planDeclinedToastMessage);
    });
  }
}

void _reviewPlanAgainAction(context, Map<String, dynamic>? actionArguments) {
  goToProgram(context, actionArguments);
}

void _changeNotificationStatus(String userId, MuraNotification notification) {
  final database = Database(userId: userId);
  notification.isResolved = true;
  notification.acceptDeclineStatus = NotificationAcceptDeclineStatus.declined;
  database.updateUserNotification(notification.toMap());
}