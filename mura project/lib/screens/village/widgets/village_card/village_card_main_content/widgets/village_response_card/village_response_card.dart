import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_avatar.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_response_list.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_response_card/widgets/village_response_content.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_response_card/widgets/village_response_flex_respond_row.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/response_input.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';

class VillageResponseCard extends StatefulWidget {
  const VillageResponseCard(
      {super.key,
      required this.reply,
      required this.parentPostId,
      required this.parentPostAuthor,
      this.parentReply,
      this.isResponseToResponse = false,
      this.isVideo = false,
      this.isStudy = false,
      required this.onDelete,
      this.onUpdate,
      required this.onReport,
      this.isTopReply = false,
      this.isTapReply = false,
      this.onAnimateToReply,
      this.isTopStudy = false,
      this.isEditPostReply,
      this.editPostReply,
      this.focusNode,
      this.editResponseToResponse,
      this.isEditResponseToResponse,
      });

  final VillageReply reply;
  final String parentPostId;
  final VillageReply? parentReply;
  final bool isResponseToResponse;
  final bool isVideo;
  final bool isStudy;
  final bool isTopReply;
  final String parentPostAuthor;
  final Function(String) onDelete;
  final VoidCallback? onUpdate;
  final VoidCallback onReport;
  final bool isTapReply;
  final bool isTopStudy;
  final Function(VillageReply)? onAnimateToReply;
  final ValueNotifier<bool>? isEditPostReply;
  final ValueNotifier<VillageReply?>? editPostReply;
  final FocusNode? focusNode;
  final ValueNotifier<bool>? isEditResponseToResponse;
  final ValueNotifier<VillageReply?>? editResponseToResponse;

  @override
  State<VillageResponseCard> createState() => _VillageResponseCardState();
}

class _VillageResponseCardState extends State<VillageResponseCard> {
  bool _showResponse = false;
  late Database database;
  late UserModel userModel;
  FocusNode focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    bool isQuestion = widget.reply.content.contains("?") && !widget.isResponseToResponse;
    bool isResponseQuestion = widget.reply.content.contains("?") && widget.isResponseToResponse;
    return GlassContainer(
      rounding: BorderRadius.zero,
      alternateColor: isQuestion && (widget.isStudy || widget.isVideo)
          ? AppColors.sgTagCardColor
          : isResponseQuestion && widget.isTopStudy && (widget.isStudy || widget.isVideo)
          ? AppColors.sgTagCardColor
          : widget.isResponseToResponse
              ? widget.isTopReply 
                ? AppColors.responseCard
                  :AppColors.responseToResponseCard
                  : AppColors.responseCard,
      margin: EdgeInsets.zero,
      opacity: 1,
      noGradient: true,
      child: DatabaseWidget(
        databaseCall: database.getUserInfoStream(userId: widget.reply.author),
        showLoading: false,
        pageGenerator: (authorData) {
          UserInfo authorUserInfo = authorData.isEmpty ? UserInfo() : UserInfo.fromMap(authorData);
          return DatabaseWidget(
            databaseCall: database.getUserInfoStream(userId: userModel.userId),
            showLoading: false,
            pageGenerator: (userData) {
              UserInfo currentUserInfo = userData.isEmpty ? UserInfo() : UserInfo.fromMap(userData);
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((!widget.isStudy && !widget.isVideo) || widget.isResponseToResponse)
                        VillageAvatar(
                          sourceUrl: authorUserInfo.avatar,
                          userId: authorUserInfo.userId,
                          size: 30),
                      VillageResponseContent(
                        userInfo: authorUserInfo,
                        reply: widget.reply,
                        isStudy: widget.isStudy,
                        isVideo: widget.isVideo,
                        isResponseToResponse: widget.isResponseToResponse,
                        isQuestion: isQuestion,
                        isResponseQuestion: isResponseQuestion),
                  ]),
                  _villageResponseRow(isQuestion, isResponseQuestion, authorUserInfo, currentUserInfo),
                  if (_showResponse)
                    ResponseInput(
                      respondToName: authorUserInfo.fullName,
                      onSubmit: (String text) => _uploadResponseToResponse(text),
                      responseToResponse: true,
                      isStudy: true,
                      isVideo: true,
                      reply: widget.parentReply,
                      checklist: currentUserInfo.checklist!,
                    ),
                ]);         
            },
            downloadMethod: DownloadMethod.stream);
        },
        downloadMethod: DownloadMethod.stream)
      
        );
  }

  Widget _villageResponseRow(isVideoQuestion, isResponseQuestion, UserInfo authorUserInfo, UserInfo currentUserInfo) => DatabaseWidget(
      databaseCall: database.getResponsesToResponsesCount(
        objectUserId: widget.parentPostAuthor,
        objectId: widget.parentPostId,
        responseId: widget.reply.id!,
        queryFilter: (collection) => collection.where(AppConstants.author, isEqualTo: userModel.userId),
        type: widget.isVideo
            ? VillageReplyType.video
            : widget.isStudy
                ? VillageReplyType.study
                : VillageReplyType.post),
      isDownloadingMap: true,
      showLoading: false,
      downloadMethod: DownloadMethod.future,
      pageGenerator: (responseData) {
        bool userReplied = (responseData[AppConstants.content] ?? 0) != 0;
        return DatabaseWidget(
          key: ValueKey(widget.reply.id),
          databaseCall: database.getResponsesToResponsesCount(
            objectUserId: widget.parentPostAuthor,
            objectId: widget.parentPostId,
            responseId: widget.reply.id!,
            type: widget.isVideo
                ? VillageReplyType.video
                : widget.isStudy
                    ? VillageReplyType.study
                    : VillageReplyType.post),
          isDownloadingMap: true,
          showLoading: false,
          pageGenerator: (responseData) {
            int numReplies = responseData[AppConstants.content] ?? 0;
            return VillageResponseFlexRespondRow(
              reply: widget.reply,
              isQuestion: isVideoQuestion,
              parentPostId: widget.parentPostId,
              parentReply: widget.parentReply,
              isResponseToResponse: widget.isResponseToResponse,
              isVideo: widget.isVideo,
              parentPostAuthor: widget.parentPostAuthor,
              authorUserInfo: authorUserInfo,
              isStudy: widget.isStudy,
              isTopReply: widget.isTopReply,
              isTopStudy: widget.isTopStudy,
              isResponseQuestion: isResponseQuestion,
              numReplies: numReplies,
              userReplied: userReplied,
              onDelete: widget.onDelete,
              onReport: widget.onReport,
              onUpdate: widget.onUpdate,
              isEditPostReply: widget.isEditPostReply ?? ValueNotifier(false),
              editPostReply: widget.editPostReply ?? ValueNotifier(null),
              focusNode: widget.focusNode ?? FocusNode(),
              editResponseToResponse: widget.editResponseToResponse ?? ValueNotifier(null),
              isEditResponseToResponse: widget.isEditResponseToResponse ?? ValueNotifier(false),
              onRespondTapped: () => _onResponseTapped(userReplied, authorUserInfo, currentUserInfo));
          },
          downloadMethod: DownloadMethod.future);
      });

  _uploadResponseToResponse(String responseContent) async {
    setState(() => _showResponse = false);
    VillageReply responseToResponse = VillageReply(
      author: userModel.userId,
      content: responseContent,
      datetime: TimeStamp.now(),
    );
    await database.uploadResponseToResponse(
        objectUserId: widget.parentPostAuthor,
        objectId: widget.parentPostId,
        responseId: widget.parentReply?.id ?? widget.reply.id!,
        responseToResponseMap: responseToResponse.toMap(),
        type: widget.isVideo
            ? VillageReplyType.video
            : widget.isStudy
                ? VillageReplyType.study
                : VillageReplyType.post);
  }

  _onResponseTapped(bool userReplied, UserInfo authorUserInfo, UserInfo currentUserInfo) {
    if(userReplied && !widget.isResponseToResponse && widget.isTapReply) {
      widget.onAnimateToReply!(widget.reply);
    } else if (userReplied && !widget.isResponseToResponse) {
      SlidingPopUp.slidingPopUpBottom(context,
        height: SlidingPopUpHeight.half,
        child: Expanded(
          child: VillageCardResponseList(
            showAllPopup: true,
            parentPostId: widget.parentPostId,
            parentReply: widget.reply,
            isResponseToResponse: true,
            isVideo: widget.isVideo,
            isStudy: widget.isStudy,
            parentPostAuthor: widget.parentPostAuthor,
            parentPostAuthorUserInfo: authorUserInfo,
            onUploadResponseToResponse: () => setState(() {}),
            onDelete: () => setState(() {}),
            onUpdate: () => setState(() {}),
            checklist: currentUserInfo.checklist!,
            editPostReply: widget.editPostReply,
            isEditPostReply: widget.isEditPostReply,
            editResponseToResponse: widget.editResponseToResponse,
            isEditResponseToResponse: widget.isEditResponseToResponse,
            focusNode: focusNode,
          )));
    } else {
      setState(() => _showResponse = !_showResponse);
    }
  }
}
