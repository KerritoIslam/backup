import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/objects/chat_member.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:geolocator/geolocator.dart';

void enterButtonOnTap(BuildContext context,
    {
    Position? currentPosition,
    required UserInfo currentUserInfo,
    required Database database,
    required Sesh sesh,
    required Function()? reloadPage}) => database.getChatParticipantSnapshot(chatId: sesh.chatId ?? "", memberId: currentUserInfo.userId)
  .then((snapshot) {
    Map<String, dynamic> rawData = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot);
    ChatMemberInfo member = ChatMemberInfo.fromMap(rawData);
    
    _updateParticipantGoToSeshScreens(context,
        currentPosition: currentPosition,
        sesh: sesh,
        lastOpened: member.lastOpened,
        reloadPage: reloadPage);
  });

void _updateParticipantGoToSeshScreens(context,
    {required Sesh sesh,
    Position? currentPosition,
    required Function()? reloadPage,
    DateTime? lastOpened}) async {
  await reloadPage?.call();
  Navigation.goToSeshScreens(context, sesh: sesh, lastOpened: lastOpened,currentPosition: currentPosition);
}
