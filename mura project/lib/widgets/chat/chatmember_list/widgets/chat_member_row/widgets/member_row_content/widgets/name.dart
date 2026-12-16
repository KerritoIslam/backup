import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/chat_types.dart';
import 'package:mura/widgets/text_display.dart';

class ChatMemberNameDisplay extends StatelessWidget {
  const ChatMemberNameDisplay({
    super.key,
    required this.member,
    required this.authorId,
    required this.isAdmin,
    required this.isSpecialGuest,
    this.chatType = ChatType.private,
  });

  final bool isSpecialGuest;
  final bool isAdmin;
  final UserInfo member;
  final String authorId;
  final ChatType chatType;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);

    String name = "";
    if (member.userId == userModel.userId) {
      name = AppLanguage.you;
    } else {
      if (chatType.isSesh || member.userId != authorId) {
        name = member.firstName;
      } else {
        if (chatType.isProgram) {
          if (isAdmin ||
              member.userType == UserType.expert.name ||
              member.userType == UserType.trainer.name ||
              isSpecialGuest) {
            name = (member.title.isNotEmpty
                    ? AppMethods.titleStringFromConstant(member.title) + " "
                    : "") +
                member.firstName;
          } else {
            name = member.generateFullName();
          }
        }
      }
    }

    return TextDisplay(text: name, fontSize: FontSize.xlargeplus);
  }
}
