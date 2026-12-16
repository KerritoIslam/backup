import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';

bool userNotAllowed(Sesh sesh, UserModel userModel, UserInfo userInfo,
    {canThrowError = false}) {
  if(sesh.participantIds.contains(userModel.userId)) return false;
  
  bool expelledFromSeshProgram = sesh.expelled != null && sesh.expelled!.contains(userModel.userId);
  bool seshInviteOnly = sesh.isOpen != null
      ? (!sesh.isOpen! && !userInfo.isInvitedTo(sesh.id!,isSeshInvite: true))
      : true;
  bool seshAlreadyStarted = !sesh.isRecurring && sesh.hasStarted && sesh.author != userModel.userId;
  bool seshLadiesRestricted = !sesh.forMen && userModel.gender == AppConstants.male;
  bool seshFellasRestricted = !sesh.forWomen && userModel.gender == AppConstants.female;


  if (userModel.isMinor && !userInfo.isInvitedTo(sesh.id!, isSeshInvite: true)) {
    if (canThrowError) throw AppLanguage.minorRestriction;
    return true;
  } else if (expelledFromSeshProgram) {
    if (canThrowError) throw AppLanguage.expelledFromSeshProgram;
    return true;
  } else if (seshInviteOnly) {
    if (canThrowError) throw AppLanguage.seshInviteOnly;
    return true;
  } else if (seshAlreadyStarted) {
    if (canThrowError) throw AppLanguage.seshAlreadyStarted;
    return true;
  } else if (seshLadiesRestricted) {
    if (canThrowError) throw AppLanguage.seshLadiesRestricted;
    return true;
  } else if (seshFellasRestricted) {
    if (canThrowError) throw AppLanguage.seshFellasRestricted;
    return true;
  }
  // If none of the restrictions apply, return false
  return false;
}