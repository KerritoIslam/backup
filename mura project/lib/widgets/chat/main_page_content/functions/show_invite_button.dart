import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/sesh_program.dart';

bool isShowChatInvite({
  required bool currentUserIsChatCreator,
  required dynamic seshProgram,
  ChatMemberInfo? member,
}) {
  if(member?.userId.isEmpty ?? false){
    return false;
  }
  if (seshProgram is Program) {
    if (seshProgram.isCapacityFull) {
      return false;
    }
    if (currentUserIsChatCreator) {
      return true;
    } else if (seshProgram.inPerson && (member?.isSpecialGuest ?? false)) {
      return true;
    }
    // In a Program, check specific conditions for invite button visibility
    if (seshProgram.closeWhenBegins != null &&
        seshProgram.closeWhenBegins! &&
        seshProgram.isGroup != null &&
        seshProgram.isGroup!) {
      // When closeWhenItBegins is selected
      return !seshProgram.hasStarted;
    } else {
      // For other cases in Program, always allow invite
      return false;
    }
  } else if (seshProgram is Sesh) {
    if (currentUserIsChatCreator) {
      return true;
    }
    // In a Sesh, check specific conditions for invite button visibility
    if (seshProgram.isRecurring) {
      // When Sesh is recurring, always allow invite
      return true;
    } else {
      // When Sesh is not recurring
      if (!currentUserIsChatCreator && !seshProgram.hasStarted) {
        // Only author can invite before Sesh starts
        return true;
      } else {
        // For other cases in Sesh, do not allow invite
        return false;
      }
    }
  }

  return false;
}
