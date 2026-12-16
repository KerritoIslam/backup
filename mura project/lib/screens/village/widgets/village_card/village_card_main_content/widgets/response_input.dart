import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/extensions/text_editing_controller.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';

class ResponseInput extends StatefulWidget {
  const ResponseInput({
    super.key,
    this.onSubmit,
    this.respondToName,
    this.responseToResponse = false,
    this.initText,
    this.isEdit = false,
    this.onChange,
    this.isReply = false,
    this.isResponse = false,
    this.forFullScreen = false,
    this.isStudyResponse = false, 
    required this.checklist,
    this.border,
    this.fillColor,
    this.isStudy = false,
    this.isVideo = false,
    this.reply,
    this.focusNode,
    this.editPostReply,
    this.isEditPostReply,
    this.isEditPost,
    this.editPost,
    this.controller,
    this.parentPostAuthor,
    this.parentReply,
    this.parentPostId,
    this.userInfo,
    this.isEditResponseToResponse,
    this.editResponseToResponse,
    this.isEditResponseOnSpu,
    this.editResponseOnSpu,
    this.isSinglePost = false,
    this.responseEditOnSpu = false
  });
  
  final bool isResponse;
  final bool isReply;
  final Function(String)? onSubmit;
  final String? respondToName;
  final bool responseToResponse;
  final String? initText;
  final bool isEdit;
  final Function(String)? onChange;
  final bool forFullScreen;
  final bool isStudyResponse;
  final Checklist checklist;
  final BoxBorder? border;
  final Color? fillColor;
  final bool isStudy;
  final bool isVideo;
  final VillageReply? reply;
  final FocusNode? focusNode;
  final ValueNotifier<VillageReply?>? editPostReply;
  final ValueNotifier<bool>? isEditPostReply;
  final ValueNotifier<bool>? isEditPost;
  final ValueNotifier<bool>? isEditResponseToResponse;
  final ValueNotifier<VillageReply?>? editResponseToResponse;
  final ValueNotifier<bool>? isEditResponseOnSpu;
  final ValueNotifier<VillageReply?>? editResponseOnSpu;
  final TextEditingController? controller;
  final String? parentPostAuthor;
  final UserInfo? userInfo;
  final String? parentPostId;
  final VillageReply? parentReply;
  final bool? isSinglePost;
  final bool responseEditOnSpu;
  final ValueNotifier<VillagePost?>? editPost;

  @override
  State<ResponseInput> createState() => _ResponseInputState();
}

class _ResponseInputState extends State<ResponseInput> with PUReplyBoxStyle {
  FocusNode focusNode = FocusNode();
  FocusNode? activeFocusNode;
  late BoldableTextFieldController controller;
  var checklistItemsLeft = false;

  @override
  void initState() {
    controller = BoldableTextFieldController(textToBold: widget.respondToName ?? "",isUnderline: false);
    if (controller.text.isEmpty && widget.responseToResponse) {
      if (!widget.forFullScreen) {
        focusNode.requestFocus();
      }
    }
    if (widget.initText != null) controller.text = widget.initText!;
    checklistItemsLeft = widget.checklist.getFalseCount() > 0;

    super.initState();
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  } 

  @override
  Widget build(BuildContext context) {
    final userModel = UserModel.of(context);
    bool isQuestion = false;
    if (widget.reply != null) {
      isQuestion = widget.reply!.content.contains("?");
    } 
    
    if (widget.isEditPost != null) {
      if (widget.isEditPost!.value) {
        widget.controller?.text = widget.editPost?.value?.content ?? "";
      }
    }

    if (widget.responseToResponse == true && widget.isEditResponseToResponse?.value == true) {
      widget.controller?.text = widget.editResponseToResponse?.value?.content ?? "";
    } 
    
    if (widget.isEditResponseOnSpu?.value == true) {
      widget.controller?.text = widget.editResponseOnSpu?.value?.content ?? "";
    } 
    
    if (widget.isEditPostReply?.value == true) {
    widget.controller?.text = widget.editPostReply?.value?.content ?? "";
    } 

    return Container(
      height: 40,
      margin: EdgeInsets.only(
        left: Dimensions.NORMAL_MARGIN,
        right: Dimensions.NORMAL_MARGIN,
        bottom: Dimensions.SLIM_MARGIN,
      ),
      decoration: (!widget.isEdit && !widget.isSinglePost!) ? BoxDecoration(
        border: widget.border,
        color: widget.fillColor ?? AppColors.white,
        borderRadius: BorderRadius.all(
          Radius.circular(Dimensions.CARD_ROUNDING),
        ),
      ) : BoxDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: TextFormField(
              onTap: () {
                if (checklistItemsLeft) {
                  AppMethods.showToast(context, message: AppLanguage.checklistIncomplete);
                }
              },
              readOnly: checklistItemsLeft,
              minLines: widget.isEdit ? 4 : 1,
              maxLines: widget.isEdit ? 7 : 1,
              
              style: widget.responseToResponse
                  ? puInputTextStyle()
                  : TextStyle(
                      fontSize: FontSize.large.fontSize,
                      color:
                          widget.isEdit ? FontColor.deepBlue.color : FontColor.primary.color,
                    ),
              decoration: widget.responseToResponse
                  ? puInputDecoration(
                      hintText: (widget.isStudy || widget.isVideo) && !isQuestion
                          ? AppLanguage.replyToCommentHint
                          : (widget.isStudy || widget.isVideo) && isQuestion
                          ? AppLanguage.replyToQuestionHint
                          : widget.responseToResponse 
                          ? AppLanguage.replyToResponseHint
                          : AppLanguage.respond,
                    )
                  : widget.isEdit || widget.isEditPostReply!.value || widget.isSinglePost!
                      ? InputDecoration(
                          border: MaterialStateOutlineInputBorder.resolveWith(
                            (states) => OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.thickWhiteBorder,
                                width: AppConstants.thickWhiteBorderWidth,
                              ),
                              borderRadius: BorderRadius.all(
                                Radius.circular(Dimensions.CARD_ROUNDING),
                              ),
                            ),
                          ),
                          contentPadding: EdgeInsets.symmetric(vertical: 9.0,horizontal: 12.0),
                          fillColor: AppColors.textField,
                          hintText: widget.isReply 
                          ? AppLanguage.updateReply 
                            : widget.isResponse 
                              ? AppLanguage.updateResponse 
                                : widget.isEditPostReply!.value 
                                  ? AppLanguage.response
                                    : widget.isSinglePost!
                                      ? AppLanguage.respond
                                        : AppLanguage.updatePost,
                          hintStyle:
                              TextStyle(fontSize: FontSize.large.fontSize, color: Colors.white),
                        )
                      : InputDecoration(
                          contentPadding: EdgeInsets.symmetric(vertical: 9.0,horizontal: 7.0),
                          filled: true,
                          border: MaterialStateOutlineInputBorder.resolveWith(
                            (states) {
                              if (widget.isEditPost != null) {
                                if (widget.isEditPost!.value) {
                                  if (states.contains(MaterialState.focused)) {
                                    return OutlineInputBorder(
                                      borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)),
                                      borderSide: BorderSide(
                                      color: AppColors.mainAccent,
                                      width: AppConstants.thinBorderWidth,
                                      ),
                                    );
                                  }
                                }
                                
                              }
                              return OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(Dimensions.CARD_ROUNDING)), 
                                borderSide: BorderSide(color: AppColors.transparent)
                              );
                            }),
                          fillColor: AppColors.textField,
                          hintText: widget.isEditPost!.value 
                          ? AppLanguage.villagePost 
                            : widget.isEditPostReply!.value 
                              ? AppLanguage.response 
                                : AppLanguage.respond,
                          hintStyle: TextStyle(
                            fontSize: FontSize.large.fontSize,
                            color: FontColor.hintText.color,
                          ),
                        ),
              focusNode:  widget.focusNode ?? focusNode,
              controller: widget.controller ?? controller,
              textAlign: TextAlign.start,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (text) {
                if (widget.isEditPost != null) {
                  if (widget.isEditPost!.value) {
                    _updateVillagePost(userId: userModel.userId, text: text);
                    widget.controller?.text = "";
                    widget.isEditPost!.value = false;
                    return;
                  }
                }

                if (widget.responseToResponse) {
                  if (widget.isEditResponseToResponse != null) {
                    if (widget.isEditResponseToResponse!.value) {
                      _updateResponseToResponse(userId: userModel.userId, text: text);
                      widget.isEditResponseToResponse?.value = false;
                      widget.controller?.text = "";
                      return;
                    }
                  }
                }

                if (widget.isEditResponseOnSpu != null) {
                  if (widget.isEditResponseOnSpu!.value) {
                    _updateResponseToPost(userId: userModel.userId, text: text);
                    widget.controller?.text = "";
                    widget.isEditResponseOnSpu!.value = false;
                    return;
                  }
                }
                  
                if (widget.isEditPostReply != null) {
                  if (widget.isEditPostReply!.value) {
                    _updateResponseToPost(userId: userModel.userId, text: text);
                    widget.controller?.text = "";
                    widget.isEditPostReply?.value = false;
                    return;
                  }
                }
                  
                if (widget.onSubmit != null) {
                  widget.onSubmit!(text);
                  controller.text = "";
                  widget.controller?.text = "";
                }
                focusNode.unfocus();
                widget.focusNode?.unfocus();
                if (!widget.isEdit) controller.text = "";
              },
              onChanged: (String text) {
                if (widget.onChange != null) widget.onChange!(text);
              },
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  widget.isStudyResponse
                      ? AppConstants.maxStudyResponseLength
                      : AppConstants.maxResponseLength,
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  _updateVillagePost({required String userId, required String text}) {
    if (text.trim().isNotEmpty) {
      VillagePost? updatedPost = widget.editPost?.value;
      String postId = updatedPost?.id ?? ''; 
      updatedPost?.content = text;
      updatedPost?.datetime = DateTime.now();

      Database database = Database(userId: userId);

      if(updatedPost != null) {
        database.updateVillagePost(postId: postId, update: updatedPost.toMap());
      }
    }
  }


  _updateResponseToPost({ required String userId, required String text }) {
    if (text.trim().isNotEmpty) {
      VillageReply editedResponse = widget.editPostReply!.value as VillageReply;
      editedResponse.content = text;
      editedResponse.datetime = DateTime.now();
      Database database = Database(userId: userId);
        database.updateResponse(
        objectUserId: widget.parentPostAuthor!,
        objectId: widget.parentPostId!,
        update: editedResponse.toMap(),
        type: widget.isVideo ? VillageReplyType.video 
          : widget.isStudy ? VillageReplyType.study
          : VillageReplyType.post
      );
    }
  }

  _updateResponseToResponse({ required String userId, required String text }) {
    if (text.trim().isNotEmpty) {
      VillageReply editedResponse = widget.editResponseToResponse!.value as VillageReply;
      editedResponse.content = text;
      editedResponse.datetime = DateTime.now();

      Database database = Database(userId: userId);
        database.updateResponseToResponse(
          objectUserId: widget.parentPostAuthor!,
          objectId: widget.parentPostId!,
          responseId: widget.parentReply!.id!,
          update: editedResponse.toMap(),
          type: widget.isVideo ? VillageReplyType.video 
          : widget.isStudy ? VillageReplyType.study
          : VillageReplyType.post
        );
    }
  }
}

mixin PUReplyBoxStyle {
  TextStyle puInputTextStyle() {
    return TextStyle(
      fontSize: FontSize.large.fontSize,
      color: FontColor.deepBlue.color,
      fontWeight: FontWeight.bold,
      
    );
  }

  InputDecoration puInputDecoration({
    required String hintText,
  }) {
    
    return InputDecoration(
        enabledBorder: OutlineInputBorderExtension.thickWhiteOutlineBorder,
        focusedBorder: OutlineInputBorderExtension.thickWhiteOutlineBorder,
        border: OutlineInputBorderExtension.thickWhiteOutlineBorder,
        hintText: hintText,
        hintStyle: TextStyle(fontSize: FontSize.large.fontSize, color: FontColor.white.color),
        contentPadding: EdgeInsets.symmetric(vertical: 9.0,horizontal: 12.0),
        );
  }
}
