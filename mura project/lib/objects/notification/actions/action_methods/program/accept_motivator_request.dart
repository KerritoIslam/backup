import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/objects/notification/enums/notification_action.dart';
import 'package:mura/objects/notification/enums/notification_type.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/top_row/widgets/motiovator_believer_invite_pu.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

void acceptMotivatorRequest(BuildContext context, Map<String, dynamic>? actionArguments,
    MuraNotification notification) async {
  if (actionArguments == null || !actionArguments.containsKey(AppConstants.requestorId)) return;

  final userModel = UserModel.of(context);
  final userId = userModel.userId;
  final otherUserId = actionArguments[AppConstants.requestorId];
  final database = Database(userId: userId);

  final otherUserInfoSnapshot = await database.downloadUserInfo(userId: otherUserId);
  final otherUserInfo = UserInfo.fromSnapshot(otherUserInfoSnapshot);

  final currentUserInfoSnapshot = await database.downloadUserInfo(userId: userId);
  final currentUserInfo = UserInfo.fromSnapshot(currentUserInfoSnapshot);

  int motivatingLength = currentUserInfo.motivatingList?.length ?? 0;
  int motivatorsLength = otherUserInfo.motivatorsList?.length ?? 0;
  if (motivatingLength >= AppConstants.maxTotalMotivating) {
    AppMethods.showToast(context, message: AppLanguage.alreadyHaveMaxMotivatingWarning);
  } else if (motivatorsLength >= AppConstants.maxTotalMotivators) {
    AppMethods.showToast(context, message: AppLanguage.alreadyHaveMaxMotivatorsWarning);
  } else {
    AppDialog.messageDialog(context,
      message: AppLanguage.motivatorRequestAcceptPUMessage,
      buttonText: AppLanguage.gotIt);
    bool hasChiefMotivator = otherUserInfo.motivatorsList?.isNotEmpty ?? false;
    final BelieverMotivator thisUser = BelieverMotivator(
        userId: userId,
        believeTime: TimeStamp.now(),
        isMotivator: true,
        isChief: !hasChiefMotivator,
        title: userModel.title,
        firstName: userModel.firstName,
        avatar: userModel.avatar,
        sex:userModel.gender!,
      presence: true);
    final BelieverMotivator userToMotivate = BelieverMotivator(
        userId: otherUserId,
        believeTime: TimeStamp.now(),
        isMotivator: true,
        isChief: !hasChiefMotivator,
        sex:otherUserInfo.sex,
      title: otherUserInfo.title,
        firstName: otherUserInfo.firstName,
        avatar: otherUserInfo.avatar,
        presence: false);
        
    database.motivateUser(userToMotivate: userToMotivate.toMap(), thisUser: thisUser.toMap());
    database.removeMotivateRequest(userIdToUnMotivate: otherUserId, thisUserId: userId);
    _changeNotificationStatus(userId, notification);
    database.believeUser(userTobelieve: userToMotivate.toMap(), thisUser: thisUser.toMap());
  }
}

void confirmMotivatorRequest(BuildContext context, Map<String, dynamic>? actionArguments,
    MuraNotification notification) async {
  if (actionArguments == null || !actionArguments.containsKey(AppConstants.userId)) return;

  final userModel = UserModel.of(context);
  final userId = userModel.userId;
  final otherUserId = actionArguments[AppConstants.motivatorId];
  final database = Database(userId: userId);


  final currentUserInfoSnapshot = await database.downloadUserInfo(userId: userId);
  final currentUserInfo = UserInfo.fromSnapshot(currentUserInfoSnapshot);

  AppDialog.glassDialog(context,
    content: MotivatorbelieverInvitePU(
      alpha2Code: null,
      isbeliever: false,
      isConfirm: true,
      currentUserInfo: currentUserInfo,
      onConfirm: (relation) => database.updateMotivatorRelation(
          currentUserId: userId,
          motivateUserId: otherUserId,
          relation: relation),
    ),
    );
  // action when confirm buttion is pressed
  _changeNotificationStatus(userId, notification);
}

void _changeNotificationStatus(String userId, MuraNotification notification) {
  final database = Database(userId: userId);
  notification.isResolved = true;
  if (notification.type == NotificationType.acceptDecline) {
    notification.acceptDeclineStatus = NotificationAcceptDeclineStatus.accepted;
  }
  database.updateUserNotification(notification.toMap());
}
