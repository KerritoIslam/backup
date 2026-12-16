import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:mura/controllers/vaudeo_call_methods.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:http/http.dart' as http;
import 'package:mura/objects/user_info.dart';

class CallUtilities{
  static final CallMethods callMethods = CallMethods();

  static dial({
    required UserModel userModel,
    required UserInfo member,
    required BuildContext context,
    required CallType callType,
    required String programId,
    required String programTitle,
    required bool isEmergency,
    String firstNameEC = ""
  }) async {
    Call call = Call(
      firstNameEC: firstNameEC,
      callerId: userModel.userId,
      callerFirstname: userModel.firstName,
      callerLastname: userModel.lastName,
      callerTitle: AppMethods.titleStringFromConstant(userModel.title),
      callerPic: userModel.avatar,
      receiverId: member.userId,
      receiverFirstname: member.firstName,
      receiverLastname: member.lastName,
      receiverPic: member.avatar,
      programId: programId,
      programTitle: programTitle,
      channelId: userModel.userId + member.userId,
      callCreateTime: DateTime.now(),
      callType: callType,
      hasDialed: true,
      isEmergency: isEmergency,
    );

    await callMethods.makeCall(call: call).then((callMade) {
      call.hasDialed = true;

      if(callMade){
        if(callType == CallType.videoCall) {
          Navigation.goToVideoCallScreen(context, call: call);
        } else {
          Navigation.goToAudioCallScreen(context, call: call);
        }
      }
    });
  }

  static Future<String?> getToken({required String channelId,required String userId,}) async {
    String url = AppConstants.agoraTokenServerUrl(channelId, userId);
    try {
      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);
      return json[AppConstants.rtcToken];
    } catch (error) {
      debugPrint(error.toString());
      rethrow;
    }
  }
}