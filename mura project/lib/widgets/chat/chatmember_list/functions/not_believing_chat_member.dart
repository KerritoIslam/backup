import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';

bool notbelievingChatMember(
    {required String memberId,
    required UserModel userModel,
    required UserInfo? userInfo}) {
  return memberId != userModel.userId &&
      userInfo != null &&
      userInfo.believingList != null &&
      !(userInfo.believingList!.indexWhere((e) => e == memberId) != -1);
}
