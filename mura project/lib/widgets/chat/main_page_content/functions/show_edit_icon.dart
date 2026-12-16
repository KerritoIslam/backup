import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/sesh_program.dart';

bool showEditIcon(ChatMessage chatMessage, dynamic seshProgram) {
  if (chatMessage.updatedatetime == null) return false;
  if (seshProgram is Program) {
    if(seshProgram.isGroup == null) return false;
    return seshProgram.isGroup! && chatMessage.updatedatetime!.isAfter(DateTime.now().subtract(AppConstants.editWindow));
  } else {
    return chatMessage.updatedatetime!.isAfter(DateTime.now().subtract(AppConstants.editWindow));
  }
}