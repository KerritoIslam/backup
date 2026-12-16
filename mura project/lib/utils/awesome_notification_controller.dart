import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/cloud_messaging.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/main.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/call_log.dart';

class AwesomeNotificationsController {

  @pragma("vm:entry-point")
  static Future<void> onDismissActionReceived(
      ReceivedAction receivedAction) async {
    const vaudeoCollection = 'vaudeo';
    const callLogs = 'call_logs';
    subscription?.cancel();
    var payload = receivedAction.payload;
    final callCollection =
        FirebaseFirestore.instance.collection(vaudeoCollection);
    final callLogsCollection = FirebaseFirestore.instance.collection(callLogs);

    await callLogsCollection
        .doc(payload![AppConstants.callId])
        .update({AppConstants.status: CallStatus.declined.name});
    await callCollection.doc(payload[AppConstants.callerId]).delete();
    await callCollection.doc(payload[AppConstants.receiverId]).delete();
  }

  @pragma("vm:entry-point")
  static Future<void> onActionReceived(ReceivedAction receivedAction) async {
    const vaudeoCollection = 'vaudeo';
    const callLogs = 'call_logs';
    subscription?.cancel();
    final callCollection =
        FirebaseFirestore.instance.collection(vaudeoCollection);
    final callLogsCollection = FirebaseFirestore.instance.collection(callLogs);
    var payload = receivedAction.payload;
    if (receivedAction.buttonKeyPressed == 'ACCEPT') {
      final userId = await AppPreferences.getUserId();
      await callLogsCollection
          .doc(payload![AppConstants.callId])
          .update({AppConstants.status: CallStatus.accepted.name});
      Navigation.goHome(navigatorKey.currentContext!, userId,
          makeFirst: true, isNotification: true);
    } else if (receivedAction.buttonKeyPressed == 'DECLINE') {
      await callLogsCollection
          .doc(payload![AppConstants.callId])
          .update({AppConstants.status: CallStatus.declined.name});
      await callCollection.doc(payload[AppConstants.callerId]).delete();
      await callCollection.doc(payload[AppConstants.receiverId]).delete();
    }
  }
}
