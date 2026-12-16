import 'package:flutter/material.dart';
import 'package:mura/widgets/show_more_text_by_line.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/response_input.dart';
import 'package:mura/utils/member_title.dart';
import 'package:mura/widgets/text_display.dart';

class VillageResponseContent extends StatelessWidget {
  const VillageResponseContent({
    super.key,
    required this.userInfo,
    required this.reply,
    this.isEdit = false,
    this.onSaveEdit,
    this.isStudy = false,
      this.isVideo = false,
    this.isResponseToResponse = false,
      this.isQuestion = false, 
    this.isResponse = false,
    this.isResponseQuestion = false,
  });
  
  final UserInfo? userInfo;
  final VillageReply reply;
  final bool isEdit;
  final Function(String)? onSaveEdit;
  final bool isStudy;
  final bool isVideo;
  final bool isResponseToResponse;
  final bool isQuestion;
  final bool isResponse;
  final bool isResponseQuestion;
  @override
  Widget build(BuildContext context) {
    String title = _userTitleName(userInfo);
    String content = ((!isStudy && !isVideo) || isResponseToResponse) ? '$title ${reply.content}' : reply.content;
    return isEdit
      ? ResponseInput(
        isResponse: isResponse,
        isReply : isResponseToResponse ,
        onChange: (String text) => onSaveEdit!(text),
        responseToResponse: false,
        initText: reply.content,
            isEdit: true,
            checklist: userInfo!.checklist!,
      )
      : Expanded(
      flex: 10,
      child: Padding(
        padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
        child: ShowMoreTextDisplayByNumLines(
            fullText: content,
            startMaxLines: 6,
            fontSize: FontSize.normalPlus,
            moreTextFontColor: FontColor.notificationBlue,
            fontColor: isQuestion || isResponseQuestion && (isStudy || isVideo)
                ? FontColor.primary
                : FontColor.white,
            retractable: false,
            inlineMore: true,
            moreTextFontSize: FontSize.large,
            boldedPhrases: [title],
        ),
      )
    );
  }
  String _userTitleName(UserInfo? user) {
    if (user != null) {
      final firstName = user.firstName;
      final title = MemberTitle.fromString(user.title);
      return title == MemberTitle.none ? "$firstName  " : "${title.humanReadable} $firstName  ";
    } else {
      return "";
    }
  }
}