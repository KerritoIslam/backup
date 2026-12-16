import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';

bool programDisabled(Program program, UserModel userModel, UserInfo? userInfo,
    Checklist? checklist,
    {required Function(String) setErrorMessage, required bool userAlreadyHaveMaxGoals}) {
  bool userIsParticipant = program.participantIds.contains(userModel.userId);
  // bool checklistItemsLeft = checklist!.getFalseCount() > 0;
  // if (checklistItemsLeft) {
  //   setErrorMessage(AppLanguage.checklistIncomplete);
  //   return true;
  // }
  bool userIsInvitedSG = program.userIsInvitedSG(userModel.userId);
  if (userIsParticipant) return false;
  if (userIsInvitedSG) return false;
  if (program.minAge >= AppConstants.minorMaxAge && userModel.isMinor) {
    setErrorMessage(AppLanguage.minorRestriction);
    return true;
  } else if (userAlreadyHaveMaxGoals) {
    setErrorMessage(AppLanguage.tooManyGoalsToEnterProgram);
    return true;
  } else if (program.expelled != null &&
      program.expelled!.contains(userModel.userId)) {
    setErrorMessage(AppLanguage.expelledFromSeshProgram);
    return true;
  } else if (program.isCapacityFull) {
    setErrorMessage(AppLanguage.programCapacityFull);
    return true;
  } else if (program.isOpen != null && !program.isOpen! && userInfo == null) {
    setErrorMessage(AppLanguage.userInfoError);
    return true;
  } else if (program.isOpen != null &&
      !program.isOpen! &&
      !program.userIsInvitedSG(userModel.userId) &&
      !userInfo!.isInvitedTo(program.id!, isSeshInvite: false)) {
    setErrorMessage(AppLanguage.programInviteOnly);
    return true;
  } else if (program.hasStarted &&
      (program.closeWhenBegins ?? false) &&
      program.author != userModel.userId) {
    setErrorMessage(AppLanguage.programAlreadyStarted);
    return true;
  } else if ((userModel.age != null ? program.minAge > userModel.age! : true) ||
      (userModel.age != null ? program.maxAge < userModel.age! : true)) {
    setErrorMessage(AppLanguage.programAgeRestricted(
        program.minAge.toString(), program.maxAge.toString()));
    return true;
  } else if (!program.forMen && userModel.gender == AppConstants.male) {
    setErrorMessage(AppLanguage.programLadiesRestricted);
    return true;
  } else if (!program.forWomen && userModel.gender == AppConstants.female) {
    setErrorMessage(AppLanguage.programFellasRestricted);
    return true;
  } else if (program.isDraft) {
    setErrorMessage(AppLanguage.programIsDraft);
    return true;
  } else {
    return false;
  }
}
