import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/call_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum CallStatus { dialled, missed, declined, accepted }

extension CallStatusExtension on CallStatus {
  static CallStatus getByName(String name) {
    Iterable<CallStatus> matches =
        CallStatus.values.where((value) => value.name == name);
    return matches.isNotEmpty ? matches.first : CallStatus.dialled;
  }
}

class CallLog {
  DateTime callCreateTime;
  String callerId;
  String receiverId;
  CallStatus status;
  String receiverPic;
  String callerPic;
  String callerTitle;
  String receiverName;
  String programId;
  CallType callType;
  bool isEmergency;
  CallLog({
    required this.callerTitle,
    required this.receiverName,
    required this.callCreateTime,
    required this.callerId,
    required this.receiverId,
    required this.status,
    required this.programId,
    required this.callType,
    required this.isEmergency,
    required this.callerPic,
    required this.receiverPic,
  });

  factory CallLog.fromMap(Map<String, dynamic> map) {
    return CallLog(
      callCreateTime:  (map[AppConstants.callCreateTime] as Timestamp).toDate(),
      callerId: map[AppConstants.callerId],
      receiverId: map[AppConstants.receiverId],
      status: CallStatusExtension.getByName(map[AppConstants.status] ?? ""),
      programId: map[AppConstants.programId] ?? "",
      callType: CallType.values[int.parse(map[AppConstants.callType])],
      isEmergency: map[AppConstants.isEmergency] ?? false,
      callerTitle: map[AppConstants.callerTitle],
      receiverName: map[AppConstants.receiverName],
      callerPic: map[AppConstants.callerPic],
      receiverPic: map[AppConstants.receiverPic],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.callerPic: callerPic,
      AppConstants.receiverPic: receiverPic,
      AppConstants.callerTitle: callerTitle,
      AppConstants.callCreateTime: callCreateTime,
      AppConstants.callerId: callerId,
      AppConstants.receiverId: receiverId,
      AppConstants.status: status.name,
      AppConstants.programId: programId,
      AppConstants.callType: callType.index.toString(),
      AppConstants.isEmergency: isEmergency,
      AppConstants.receiverName: receiverName,
    };
  }
}
