import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/call_log.dart';
import 'package:mura/models/call_model.dart';

class CallMethods {
  final _vaudeoCollection = 'vaudeo';
  final _callLogs = 'call_logs';
  late CollectionReference callCollection;
  late CollectionReference callLogsCollection;

  CallMethods() {
    callCollection = FirebaseFirestore.instance.collection(_vaudeoCollection);
    callLogsCollection = FirebaseFirestore.instance.collection(_callLogs);
  }
  Stream<DocumentSnapshot> callStream({required String uid}) =>
      callCollection.doc(uid).snapshots();

  Future<bool> makeCall({required Call call}) async {
    try {
      final CallLog callLog = CallLog(
        callerPic: call.callerPic,
        receiverPic: call.receiverPic,
        callerTitle: "${call.callerTitle} ${call.callerName}",
        receiverName: call.receiverName,
        callCreateTime: call.callCreateTime,
        callerId: call.callerId,
        receiverId: call.receiverId,
        status: CallStatus.dialled,
        programId: call.programId,
        callType: call.callType,
        isEmergency: call.isEmergency,
      );
      call.hasDialed = true;
      Map<String, dynamic> hasDialledMap = call.toMap(call);

      call.hasDialed = false;
      Map<String, dynamic> hasNotDialledMap = call.toMap(call);

      await callCollection.doc(call.callerId).set(hasDialledMap);
      await callCollection.doc(call.receiverId).set(hasNotDialledMap);
      await callLogsCollection
          .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
          .set(callLog.toMap());
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<bool> checkCallStatus({required Call call}) async {
    DocumentSnapshot docSnapshot = await callLogsCollection
        .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
        .get();
    if (docSnapshot.exists) {
      Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
      if (data[AppConstants.status] == CallStatus.accepted.name) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> endCall({required Call call}) async {
    try {
      await callCollection.doc(call.callerId).delete();
      await callCollection.doc(call.receiverId).delete();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<bool> closeCall({required Call call}) async {
    try {
      DocumentSnapshot docSnapshot = await callLogsCollection
          .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
          .get();

      if (docSnapshot.exists) {
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
        if (data[AppConstants.status] != CallStatus.accepted.name) {
          await callLogsCollection
              .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
              .update({AppConstants.status: CallStatus.missed.name});
        }
      }
      await callCollection.doc(call.callerId).delete();
      await callCollection.doc(call.receiverId).delete();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<void> declineCall({required Call call}) async {
    try {
      await callLogsCollection
          .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
          .update({AppConstants.status: CallStatus.declined.name});
      await callCollection.doc(call.callerId).delete();
      await callCollection.doc(call.receiverId).delete();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> acceptCall({required Call call}) async {
    try {
      await callLogsCollection
          .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
          .update({AppConstants.status: CallStatus.accepted.name});
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> missedCall({required Call call}) async {
    try {
      await callLogsCollection
          .doc("${call.callCreateTime.toIso8601String()}${call.channelId}")
          .update({AppConstants.status: CallStatus.missed.name});
      await callCollection.doc(call.callerId).delete();
      await callCollection.doc(call.receiverId).delete();
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
