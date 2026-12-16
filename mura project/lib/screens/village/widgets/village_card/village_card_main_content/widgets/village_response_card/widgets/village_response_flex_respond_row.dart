import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_response_card/widgets/village_response_ellipses_tappable.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_response_card/widgets/village_response_icon.dart';
import 'package:mura/utils/member_title.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/verified_certified_icon.dart';

class VillageResponseFlexRespondRow extends StatefulWidget {
  const VillageResponseFlexRespondRow({
    super.key,
    required this.reply,
    required this.onRespondTapped,
    required this.parentPostId,
    this.parentReply,
    this.isResponseToResponse = false,
    this.isVideo = false,
    this.parentPostAuthor,
    required this.authorUserInfo,
    this.isStudy = false,
    required this.numReplies,
    required this.userReplied,
    this.isQuestion = false,
    required this.onDelete,
    required this.onUpdate,
    required this.onReport,
    this.isNormalStudyReponse = true,
    this.isTopReply = false,
    this.isTopStudy = false,
    this.isResponseQuestion = false,
    required this.isEditPostReply,
    required this.editPostReply,
    required this.editResponseToResponse,
    required this.isEditResponseToResponse,
    required this.focusNode
  });

  final VillageReply reply;
  final VoidCallback onRespondTapped;
  final String parentPostId;
  final VillageReply? parentReply;
  final bool isResponseToResponse;
  final bool isVideo;
  final String? parentPostAuthor;
  final UserInfo authorUserInfo;
  final bool isStudy;
  final int numReplies;
  final bool userReplied;
  final bool isQuestion;
  final Function(String) onDelete;
  final VoidCallback? onUpdate;
  final VoidCallback onReport;
  final bool isNormalStudyReponse;
  final bool isTopReply;
  final bool isTopStudy; 
  final bool isResponseQuestion; 
  final ValueNotifier<bool>? isEditPostReply;
  final ValueNotifier<VillageReply?> editPostReply;
  final ValueNotifier<bool>? isEditResponseToResponse;
  final ValueNotifier<VillageReply?> editResponseToResponse;
  final FocusNode focusNode;

  @override
  State<VillageResponseFlexRespondRow> createState() => _VillageResponseFlexRespondRowState();
}

class _VillageResponseFlexRespondRowState extends State<VillageResponseFlexRespondRow> {
  late Database database;
  late UserModel userModel;
  bool topReplyFlex = false;

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    int numFlexes = widget.reply.likes!.length;
    double iconSize = 17;
    return Padding(
      padding: EdgeInsets.only(left: Dimensions.SLIM_MARGIN, right: Dimensions.SLIM_MARGIN),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextDisplay(
            text: widget.reply.datetime.chatFormatted,
            fontColor: widget.isResponseQuestion || widget.isQuestion || widget.isResponseQuestion && (widget.isStudy || widget.isVideo)
                ? FontColor.primary
                : FontColor.white,
            fontSize: FontSize.smaller,
          ),
          SizedBox(
            height: Dimensions.SMALL_ICON_SIZE,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((widget.isStudy || widget.isVideo) && !widget.isResponseToResponse) ...[
                  TextDisplay(
                    text: _userTitleName(widget.authorUserInfo),
                    fontColor: widget.isQuestion ? FontColor.primary : FontColor.white,
                  ),
                  VerifiedCertifiedIcon(
                    userInfo: widget.authorUserInfo,
                    iconSize: iconSize,
                    whiteVersion: widget.isQuestion ? false : true,
                  )
                ],
                if (!(widget.isStudy &&
                    !widget.isResponseToResponse &&
                    !widget.isNormalStudyReponse &&
                    !widget.isTopReply)) ...[
                  if (widget.reply.likes!.contains(userModel.userId))
                    TextDisplay(
                      text: numFlexes.thousandsRoundedtoHundredths,
                      fontColor: widget.isResponseQuestion || widget.isQuestion && (widget.isStudy || widget.isVideo) ? FontColor.primary : FontColor.white,
                    ),
                  Space(
                    spacing: Spacing.small,
                  ),
                  VillageResponseIcon(
                      showSelectedFlex: widget.reply.likes!.contains(userModel.userId),
                      isFlex: true,
                      imagepath: Assets.flex_unselected,
                      onTap: _onLike,
                      isPost: !widget.isStudy && !widget.isVideo,
                      iconSize: iconSize,
                      isQuestion: widget.isQuestion,
                      isResponseQuestion: widget.isResponseQuestion),
                ],
                Space(
                  spacing: Spacing.small,
                ),
                if (!widget.isResponseToResponse) ...[
                  if (widget.userReplied)
                    TextDisplay(
                      text: widget.numReplies.thousandsRoundedtoHundredths,
                      fontColor: widget.isQuestion && (widget.isStudy || widget.isVideo)
                          ? FontColor.primary
                          : FontColor.white,
                    ),
                  VillageResponseIcon(
                    imagepath:
                        widget.numReplies > 0 ? Icons.mode_comment : Icons.mode_comment_outlined,
                    isIcon: true,
                    onTap: widget.onRespondTapped,
                    iconSize: iconSize,
                    isPost: !widget.isStudy && !widget.isVideo,
                    isQuestion: widget.isQuestion,
                    isResponseQuestion: widget.isResponseQuestion
                  ),
                  Space(spacing: Spacing.small),
                ],
                if (widget.isTopReply) ...[
                  TextDisplay(
                    text: widget.numReplies.thousandsRoundedtoHundredths,
                    fontColor: widget.isQuestion || widget.isResponseQuestion && (widget.isStudy || widget.isVideo)
                        ? FontColor.primary
                        : FontColor.white,
                  ),
                  VillageResponseIcon(
                    imagepath:
                        widget.numReplies > 0 ? Icons.mode_comment : Icons.mode_comment_outlined,
                    isIcon: true,
                    onTap: () {},
                    iconSize: iconSize,
                    isPost: !widget.isStudy && !widget.isVideo,
                    isQuestion: widget.isQuestion,
                    isResponseQuestion: widget.isResponseQuestion,
                    isTopReply: widget.isTopReply,
                  ),
                  Space(spacing: Spacing.small),
                ],
                if (widget.reply.author == UserModel.of(context).userId)
                  VillageResponseEllipsesTappable(
                    reply: widget.reply,
                    userInfo: widget.authorUserInfo,
                    parentPostId: widget.parentPostId,
                    parentReply: widget.parentReply,
                    isResponseToResponse: widget.isResponseToResponse,
                    isVideo: widget.isVideo,
                    parentPostAuthor: widget.parentPostAuthor,
                    iconSize: iconSize,
                    isStudy: widget.isStudy,
                    isQuestion: widget.isQuestion,
                    onDelete: widget.onDelete,
                    onUpdate: widget.onUpdate,
                    onReport: widget.onReport,
                    isResponseQuestion: widget.isResponseQuestion,
                    isEditPostReply: widget.isEditPostReply ?? ValueNotifier(false),
                    editPostReply: widget.editPostReply,
                    focusNode: widget.focusNode,
                    editResponseToResponse: widget.editResponseToResponse,
                    isEditResponseToResponse: widget.isEditResponseToResponse ?? ValueNotifier(false),
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onLike() {
    if (!widget.isResponseToResponse) {
      if (!widget.reply.likes!.contains(userModel.userId)) {
        widget.reply.likes!.add(userModel.userId);
        _onLikeHelper(widget.reply);
      } else {
        widget.reply.likes!.remove(userModel.userId);
        _onLikeHelper(widget.reply);
      }
    } else {
      // this is to rebuild the widget to update the flex count in top reply in replies to responses
      if (widget.isTopReply) {
        setState(() {
          topReplyFlex = !topReplyFlex;
        });
      }
      if (widget.parentReply != null) {
        if (!widget.reply.likes!.contains(userModel.userId)) {
          widget.reply.likes!.add(userModel.userId);
        } else {
          widget.reply.likes!.remove(userModel.userId);
        }
        _onLikeHelper(widget.reply);
      }
    }
  }

  void _onLikeHelper(VillageReply replyToUpdate) {
    if (widget.isTopReply) {
      database.updateResponse(
        objectUserId: widget.parentPostAuthor!,
        objectId: widget.parentPostId,
        update: replyToUpdate.toMap(),
        type: widget.isVideo
            ? VillageReplyType.video
            : widget.isStudy
                ? VillageReplyType.study
                : VillageReplyType.post);
    } else if(widget.isResponseToResponse) {
      database.updateResponseToResponse(
          objectUserId: widget.parentPostAuthor!,
          objectId: widget.parentPostId,
          responseId: widget.parentReply!.id!,
          update: replyToUpdate.toMap(),
          type: widget.isVideo
              ? VillageReplyType.video
              : widget.isStudy
                  ? VillageReplyType.study
                  : VillageReplyType.post);
    } else {
      database.updateResponse(
          objectUserId: widget.parentPostAuthor!,
          objectId: widget.parentPostId,
          update: replyToUpdate.toMap(),
          type: widget.isVideo
              ? VillageReplyType.video
              : widget.isStudy
                  ? VillageReplyType.study
                  : VillageReplyType.post);
    }
    widget.onUpdate?.call();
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
