import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/objects/user_info.dart';


void acceptBelieverRequest(BuildContext context, Map<String, dynamic>? actionArguments,
    MuraNotification notification) async {
  if (actionArguments == null || !actionArguments.containsKey(AppConstants.requestorId)) return;

  final userModel = UserModel.of(context);
  final userId = userModel.userId;
  final otherUserId = actionArguments[AppConstants.requestorId];
  final database = Database(userId: userId);

  final otherUserInfoSnapshot = await database.downloadUserInfo(userId: otherUserId);
  final otherUserInfo = UserInfo.fromSnapshot(otherUserInfoSnapshot);

  final BelieverMotivator thisUser = BelieverMotivator(
      userId: userId,
      believeTime: TimeStamp.now(),
      isMotivator: false,
      isChief: false,
      sex: userModel.gender ?? 'm',
      title: userModel.title,
      firstName: userModel.firstName,
      avatar: userModel.avatar,
      presence: true);
  final BelieverMotivator userToBelieve = BelieverMotivator(
      userId: otherUserId,
      believeTime: TimeStamp.now(),
      isMotivator: false,
      isChief: false,
      sex: otherUserInfo.sex,
      title: otherUserInfo.title,
      firstName: otherUserInfo.firstName,
      avatar: otherUserInfo.avatar,
      presence: false);

  database.believeUser(userTobelieve: userToBelieve.toMap(), thisUser: thisUser.toMap());
  database.removeBelieveRequest(userIdToDisbelieve: otherUserId, thisUserId: userId);
  _changeNotificationStatus(database, notification, true);
}

void declineBelieverRequest(BuildContext context, Map<String, dynamic>? actionArguments,
    MuraNotification notification) async {
  if (actionArguments == null || !actionArguments.containsKey(AppConstants.requestorId)) return;
  final userModel = UserModel.of(context);
  final userId = userModel.userId;
  final otherUserId = actionArguments[AppConstants.requestorId];
  final database = Database(userId: userId);
  
  database.removeBelieveRequest(userIdToDisbelieve: otherUserId, thisUserId: userId);
  _changeNotificationStatus(database, notification, false);
}

void _changeNotificationStatus(Database database, MuraNotification notification, bool isAccepted) {
  notification.isResolved = true;
  notification.acceptDeclineStatus = isAccepted ? NotificationAcceptDeclineStatus.accepted : NotificationAcceptDeclineStatus.declined;
  database.updateUserNotification(notification.toMap());
}
