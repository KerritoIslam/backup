import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/notification.dart';

void declineMotivatorRequest(BuildContext context, Map<String, dynamic>? actionArguments,
    MuraNotification notification) async {
  if (actionArguments == null || !actionArguments.containsKey(AppConstants.requestorId)) return;
  final userModel = UserModel.of(context);
  final userId = userModel.userId;
  final otherUserId = actionArguments[AppConstants.requestorId];
  final database = Database(userId: userId);
  
  database.removeMotivateRequest(userIdToUnMotivate: otherUserId, thisUserId: userId);
  _changeNotificationStatus(userId, notification);
}

void _changeNotificationStatus(String userId, MuraNotification notification) {
  final database = Database(userId: userId);
  notification.isResolved = true;
  notification.acceptDeclineStatus = NotificationAcceptDeclineStatus.declined;
  database.updateUserNotification(notification.toMap());
}
