import 'package:mura/miscellaneous/constants/app_constants.dart';

enum CallType { voiceCall, videoCall }

class Call {
  String callerId;
  String callerFirstname;
  String callerLastname;
  String callerTitle;
  String callerPic;
  String receiverId;
  String receiverFirstname;
  String receiverLastname;
  String receiverPic;
  String channelId;
  DateTime callCreateTime;
  String programId;
  String programTitle;
  bool hasDialed;
  CallType callType;
  bool isEmergency;
  String firstNameEC;

  Call({
    required this.callerId,
    required this.callerFirstname,
    required this.callerLastname,
    required this.callerTitle,
    required this.callerPic,
    required this.receiverId,
    required this.receiverFirstname,
    required this.receiverLastname,
    required this.receiverPic,
    required this.channelId,
    required this.hasDialed,
    required this.callType,
    required this.callCreateTime,
    required this.programId,
    required this.programTitle,
    required this.isEmergency,
    required this.firstNameEC
  });

  String get callerName => '$callerFirstname $callerLastname';
  String get receiverName => '$receiverFirstname $receiverLastname';

  Map<String, dynamic> toMap(Call call) {
    return {
      AppConstants.callerId: call.callerId,
      AppConstants.callerFirstname: call.callerFirstname,
      AppConstants.callerLastname: call.callerLastname,
      AppConstants.callerTitle: call.callerTitle,
      AppConstants.callerPic: call.callerPic,
      AppConstants.receiverId: call.receiverId,
      AppConstants.receiverFirstname: call.receiverFirstname,
      AppConstants.receiverLastname: call.receiverLastname,
      AppConstants.receiverPic: call.receiverPic,
      AppConstants.channelId: call.channelId,
      AppConstants.hasDialed: call.hasDialed,
      AppConstants.callType: call.callType == CallType.videoCall ? 0 : 1,
      AppConstants.callCreateTime: call.callCreateTime.toIso8601String(),
      AppConstants.programId: call.programId,
      AppConstants.programTitle: call.programTitle,
      AppConstants.isEmergency : call.isEmergency,
      AppConstants.firstNameEC : call.firstNameEC,
    };
  }

  factory Call.fromMap(Map<String, dynamic> json) {
    return Call(
      callerId: json[AppConstants.callerId],
      callerTitle: json[AppConstants.callerTitle],
      callerFirstname: json[AppConstants.callerFirstname],
      callerLastname: json[AppConstants.callerLastname],
      callerPic: json[AppConstants.callerPic],
      receiverId: json[AppConstants.receiverId],
      receiverFirstname: json[AppConstants.receiverFirstname],
      receiverLastname: json[AppConstants.receiverLastname],
      receiverPic: json[AppConstants.receiverPic],
      channelId: json[AppConstants.channelId],
      hasDialed: json[AppConstants.hasDialed],
      callCreateTime: DateTime.parse(json[AppConstants.callCreateTime]),
      callType: json[AppConstants.callType] == 0 ? CallType.videoCall : CallType.voiceCall,
      programId: json[AppConstants.programId],
      programTitle: json[AppConstants.programTitle],
      isEmergency: json[AppConstants.isEmergency],
      firstNameEC: json[AppConstants.firstNameEC], 
    );
  }
}