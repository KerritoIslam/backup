import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/dialog_content.dart';
import 'package:geolocator/geolocator.dart';

import 'join_button_validation.dart';

void joinButtonOnTap(BuildContext context,
    {required Position currentPosition,
    required bool showSeshBeVigilantWarning,
    required Database database,
    required UserModel userModel,
    required UserInfo currentUserInfo,
    required Sesh sesh,
    required Function()? reloadPage}) async {
  bool notAllowedUser = false;
  String errorMessage = AppLanguage.pleaseWait;
  try {
    notAllowedUser = userNotAllowed(sesh, userModel, currentUserInfo, canThrowError: true);
  } catch (e) {
    errorMessage = e.toString();
    notAllowedUser = true;
  }
  if (notAllowedUser) {
    AppMethods.showToast(context, message: errorMessage);
  } else {
    await database.getChatParticipantSnapshot(chatId: sesh.chatId ?? "", memberId: currentUserInfo.userId)
    .then((snapshot) {
      Map<String, dynamic> rawData = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot);
      ChatMemberInfo member = ChatMemberInfo.fromMap(rawData);
      
      if (showSeshBeVigilantWarning) {
        AppDialog.titledDialog(context,
            title: AppLanguage.beVigilant,
            content: RemindNoMoreDialogContent(
                body: AppLanguage.seshJoinWarningMessage,
                onGotItClick: () {
                  _addParticipantAndGoToSeshScreens(context,
                      currentPosition: currentPosition,
                      currentUserInfo: currentUserInfo,
                      database: database,
                      sesh: sesh,
                      lastOpened: member.lastOpened,
                      reloadPage: reloadPage);
                }));
      } else {
        _addParticipantAndGoToSeshScreens(context,
            currentPosition:currentPosition,
            database: database,
            sesh: sesh,
            lastOpened: member.lastOpened,
            reloadPage: reloadPage, 
            currentUserInfo: currentUserInfo);
      }
    });
  }
}

Future<void> _addParticipantAndGoToSeshScreens(context,
    {required Database database,
    required Sesh sesh,
    required Position currentPosition,
    required UserInfo currentUserInfo,
    DateTime? lastOpened,
    required Function()? reloadPage})  async {
  
   String senderId = "";
    senderId = currentUserInfo.seshInvites!.firstWhere((element) => element.seshProgramId == sesh.id,
    orElse: () => 
    Invite(senderId: "",email: "",seshProgramId: "", notes: ''),).senderId;
  await AppMethods.wrapActionInPopUpLoadingScreen(
    context,
    () async {
      await database.addParticipantToSesh(
        //invitation sender ID
      invitationSender: senderId,
      sesh: sesh.toMap(),
      participantAsMap: {
        AppConstants.userId: currentUserInfo.userId,
        AppConstants.firstName: currentUserInfo.firstName,
        AppConstants.lastName: currentUserInfo.lastName,
      },
      participantFirstName: currentUserInfo.firstName);
      if(senderId !=""){
        await database.removeUserSeshInvite(invitedUserId: currentUserInfo.userId, seshId: sesh.id!);
      }
  },
  );

  if (reloadPage != null) await reloadPage();
  Navigation.goToSeshScreens(context, sesh: sesh, lastOpened: lastOpened);
}
