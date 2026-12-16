import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/main.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/dialogs/dialog_content.dart';
import 'package:mura/widgets/health_card/functions/show_health_card.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/fe_popup.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import '../../../../../objects/sesh_program.dart';
import 'package:geolocator/geolocator.dart';

void priceButtonOnTap(context, {
  required bool programDisabled,
  required String errorMessage,
  required Program program,
  required UserModel userModel,
  required Database database,
  Position? currentPosition,
  required UserInfo userInfo,
  required Function()? reloadPage,
  required bool userAlreadyParticipant,
  Map<String, dynamic>? programAuthorLocation,
  bool isMatch = false,
  bool programScreens = false,
  String buttonText = ''
}) {
  // final db = Database();
  // ...removed debug print...
  // db.incrementUserProgramsJoinedCount(userInfo: userInfo);
  // return;
  if (programScreens) {
    AppMethods.showToast(context, message: AppLanguage.youAreAlreadyInProgram);
    return;
  }

  if (programDisabled) {
    AppMethods.showToast(context, message: errorMessage);
  } else {
    
    // Add user to program if they are not already included
    if (!userAlreadyParticipant) {
      int joinedCount = userInfo.getUserProgramsJoinedCountForToday;
      if (joinedCount > 0 && joinedCount % 4 == 0) {
        AppDialog.titledDialog(context,
            title: AppLanguage.beVigilant,
            content: RemindNoMoreDialogContent(
                body: AppLanguage.programJoinWarningMessage,
                onGotItClick: () {
                  _addParticipantAndGoToProgramScreens(context,
                      database: database,
                      program: program,
                      reloadPage: reloadPage,
                      userAlreadyParticipant: userAlreadyParticipant,
                      userModel: userModel,
                      currentPosition: currentPosition,
                      userInfo: userInfo,
                      isMatch: isMatch,
                      programAuthorLocation: programAuthorLocation ?? {},
                      buttonText: buttonText);
                }));
      } else {
        _addParticipantAndGoToProgramScreens(context,
            database: database,
            program: program,
            reloadPage: reloadPage,
            userAlreadyParticipant: userAlreadyParticipant,
            userModel: userModel,
            currentPosition: currentPosition,
            userInfo: userInfo,
            isMatch: isMatch,
            programAuthorLocation: programAuthorLocation ?? {},
            buttonText: buttonText);
      }
    } else {
      _goToProgramScreens(context, program, currentPosition, database, userModel, userInfo,
          reloadPage, userAlreadyParticipant);
    }
  }
}

void _addParticipantAndGoToProgramScreens(
  context, {
  required Database database,
  required UserModel userModel,
  required Program program,
  Position? currentPosition,
  required UserInfo userInfo,
  required bool userAlreadyParticipant,
  required Function()? reloadPage,
  bool? isMatch,
  Map<String, dynamic>? programAuthorLocation,
  String? buttonText
}) async{

  String senderId = "";
   try {
    senderId = userInfo.programInvites!.firstWhere((element) => element.seshProgramId == program.id).senderId;
    } catch (e) {
      senderId = "";
    }
  if(program.userIsInvitedSG(userModel.userId)) {
    await AppMethods.wrapActionInPopUpLoadingScreen(
      context,
      () async {
        await database.addSGToProgram(programId: program.id!, sgUserId: userModel.userId);
        await database.removeUserProgramInvite(
            invitedUserId: userModel.userId, programId: program.id!);
        await database.addParticipantToProgram(
          invitationSender: senderId,
          userInfo: userInfo,
          program: program,
          participant: Participant(userId: userModel.userId, isSpecialGuest: true),
          participantFirstName: userModel.firstName,
          addGoalsToParticipant: false,
          incrementProgramsJoinedCount: false
        );
        await reloadPage?.call();
      },
      infoMessages: [
        AppLanguage.addingYouToProgram,
        AppLanguage.alertingTheSpecialist,
        AppLanguage.fewMoreThings
      ],
      period: Duration(seconds: 6),
    );
    program.specialGuest = userModel.userId;
    program.invitedSpecialGuest = null;
    _goToProgramScreens(context, program, currentPosition, database, userModel, userInfo,
        reloadPage, userAlreadyParticipant);
    return;
  } else {
    if (program.isGroup != null &&
        program.isGroup! &&
        program.userHasAvailableFirstExperience(userModel.userId)) {
      groupProgramFEPopUp(context,
          onSkipFE: () {
            showHealthCard(
              context, 
              healthCardUserId: userModel.userId, 
              program: program,
              programAuthorLocation: programAuthorLocation ?? {},
              isMatch: isMatch ?? false,
              buttonText: buttonText ?? '',
              onSubmit: (Participant participant) {
              program.firstExperienceList!.skipGroupFE(userModel.userId);
              onSubmit(
                context: context,
                invitationSender: senderId,
                participant: participant,
                currentPosition: currentPosition,
                userInfo: userInfo,
                database: database,
                program: program,
                userModel: userModel,
                reloadPage: reloadPage,
                useFirstExperience: false,
              );
            }
          );
      },
      onTakeFE: () => 
        showHealthCard(
          context,
          healthCardUserId: userModel.userId,
          program: program,
          programAuthorLocation: programAuthorLocation ?? {},
          isMatch: isMatch ?? false,
          buttonText: buttonText ?? '',
          onSubmit: (Participant participant) => 
            onSubmit(
              context: context,
              invitationSender: senderId,
              participant: participant,
              currentPosition: currentPosition,
              userInfo: userInfo,
              database: database,
              program: program,
              userModel: userModel,
              reloadPage: reloadPage,
              useFirstExperience: true,
            )
        )
      );
    }
    else if(program.userHasAvailableFirstExperience(userModel.userId)) {
      personalProgramFEPopUp(
    context,
    capacity: program.capacity,
    onOkClick: () => 
      showHealthCard(
        context,
        healthCardUserId: userModel.userId,
        program: program,
        programAuthorLocation: programAuthorLocation ?? {},
        isMatch: isMatch ?? false,
        buttonText: buttonText ?? '',
        onSubmit: (Participant participant) =>
          onSubmit(
            context: context,
            participant: participant,
            invitationSender: senderId,
            database: database,
            program: program,
            userModel: userModel,
            reloadPage: reloadPage,
            useFirstExperience: true,
            currentPosition: currentPosition,
            userInfo: userInfo,
          ),
      )
    );
    } else {
      showHealthCard(
        context,
        healthCardUserId: userModel.userId,
        program: program,
        programAuthorLocation: programAuthorLocation ?? {},
        isMatch: isMatch ?? false,
        buttonText: buttonText ?? '',
        onSubmit: (Participant participant) =>
          onSubmit(
            context: context,
            participant: participant,
            invitationSender: senderId,
            currentPosition: currentPosition,
            userInfo: userInfo,
            database: database,
            program: program,
            userModel: userModel,
            reloadPage: reloadPage,
            useFirstExperience: false,
          )
      );
    }
  }
}

void _goToProgramScreens(
    BuildContext context,
    Program program,
    Position? currentPosition,
    Database database,
    UserModel userModel,
    UserInfo userInfo,
    Function()? reloadPage,
    bool userAlreadyParticipant,
    {bool isNewParticipant = false}) async {
  final snapshot = await database.getChatParticipantSnapshot(chatId: program.chatId ?? "", memberId: userModel.userId);
  var rawData = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot, assignId: true);
  ChatMemberInfo member = ChatMemberInfo.fromMap(rawData);

  Navigation.goToProgramScreens(navigatorKey.currentContext!,
      program: program,
      lastOpened: member.lastOpened,
      currentPosition: currentPosition,
      onReturnPop: () => reloadPage?.call(),
      showPopUpOnEnter: !program.hasDisclaimer || !isNewParticipant
          ? null
          : () => AppDialog.disclaimerPU(navigatorKey.currentContext!, program.disclaimer!));
}

void onSubmit({
  required BuildContext context,
  required Participant participant,
  Position? currentPosition,
  required UserInfo userInfo,
  required String invitationSender,
  required Database database,
  required Program program,
  required UserModel userModel,
  required Function()? reloadPage,
  required bool useFirstExperience,
}) async {
  await AppMethods.wrapActionInPopUpLoadingScreen(
    context,
    () async {
      await database.removeUserProgramInvite(
          invitedUserId: userModel.userId, programId: program.id!);
      if (useFirstExperience && program.isGroup!) {
        program.firstExperienceList!
            .startFETimer(userModel.userId, program.nextOccurrenceEndTime());
      }
      if (useFirstExperience && !program.isGroup!) {
      } else if (!useFirstExperience && !program.isGroup!) {
        database.updateAuthorsNumServed(authorId: program.author, clientId: userModel.userId);
      }
      else {
       chargeUser();
      }
      await database.addParticipantToProgram(
        invitationSender: invitationSender,
        addGoalsToParticipant: !useFirstExperience,
        program: program,
        participant: participant,
        participantFirstName: userModel.firstName,
        incrementProgramsJoinedCount: true,
        userInfo: userInfo,
      );
      await reloadPage?.call();
    },
    infoMessages: [
      AppLanguage.addingYouToProgram,
      AppLanguage.alertingTheSpecialist,
      AppLanguage.fewMoreThings
    ],
    period: Duration(seconds: 4),
  );
  Navigator.pop(context); // Health Card Pop up
  _goToProgramScreens(
      context, program, currentPosition, database, userModel, userInfo, reloadPage, true,
      isNewParticipant: true);
}

void chargeUser() {
  debugPrint('Charge User Not implemented');
}