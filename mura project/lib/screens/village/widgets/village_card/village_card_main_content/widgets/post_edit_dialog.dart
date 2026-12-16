import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_content.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_response_card/widgets/village_response_content.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

void launchPostReplyEditDialog(BuildContext context, {
  required dynamic postReply,
  bool isReply = false,
  required UserInfo userInfo,
  String? parentPostId,
  String? parentReplyId,
  bool isResponseToResponse = false,
  bool isVideo = false,
  String? parentPostAuthor,
  bool isStudy = false,
  required VoidCallback? onUpdate
}) => AppDialog.glassDialog(
  context,
  height: DialogPopUpHeight.smallPlus,
  content: PostReplyEditDialog(
    postReply: postReply,
    isReply: isReply,
    userInfo: userInfo,
    parentPostId: parentPostId,
    isResponseToResponse: isResponseToResponse,
    parentReplyId: parentReplyId,
    isVideo: isVideo,
    parentPostAuthor: parentPostAuthor,
    isStudy: isStudy,
    onUpdate: onUpdate
  )
);

class PostReplyEditDialog extends StatefulWidget {
  const PostReplyEditDialog({
    super.key,
    required this.postReply,
    this.isReply = false,
    required this.userInfo,
    this.parentPostId,
    this.parentReplyId,
    this.isResponseToResponse = false,
    this.isVideo = false,
    this.parentPostAuthor,
    this.isStudy = false,
    required this.onUpdate
  });

  final dynamic postReply;
  final bool isReply;
  final UserInfo userInfo;
  final String? parentPostId;
  final String? parentReplyId;
  final bool isResponseToResponse;
  final bool isVideo;
  final String? parentPostAuthor;
  final bool isStudy;
  final VoidCallback? onUpdate;

  @override
  State<PostReplyEditDialog> createState() => _PostReplyEditDialogState();
}

class _PostReplyEditDialogState extends State<PostReplyEditDialog> {
  String editedContent = "";

  @override
  void initState() {
    editedContent = widget.postReply.content;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    dynamic bcastType;
     try {
      bcastType = widget.postReply?.bcastType;
    } catch (e) {
      bcastType = null;
    }
    return GlassContainer(
        child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Space(),
          TextDisplay(text: widget.isResponseToResponse ?  AppLanguage.editReply :  widget.isReply ? AppLanguage.editResponse  :  AppLanguage.editPost,
                      fontWeight: FontWeight.bold,
                      overflow: TextOverflow.ellipsis,
                      fontColor: FontColor.deepBlue,
                      fontSize: FontSize.xlarge,),
          Space(),
          widget.isReply
            ? Expanded(
              child: VillageResponseContent(
                isResponse : widget.isReply,
                isResponseToResponse: widget.isResponseToResponse,
                userInfo: widget.userInfo,
                reply: widget.postReply,
                isEdit: true,
                onSaveEdit: (String text) => setState(() => editedContent = text),
              ),
            )
            : Expanded(
              child: VillageContent(
                isResponse : widget.isReply,
                isResponseToResponse: widget.isResponseToResponse,
                post: widget.postReply,
                isEdit: true,
                onSaveEdit: (String text) => setState(() => editedContent = text),
                checklist: widget.userInfo.checklist!,
              ),
            ),
          Space(),
          Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Row(
              children: [
                Expanded(
                  child: SaveButton(
                    height: 50,
                    text: bcastType != null ? AppLanguage.post : AppLanguage.save,
                    onTap: () async {
                      if (widget.isReply) {
                        VillageReply editedReply = widget.postReply;
                        editedReply.updatedatetime = DateTime.now();
                        editedReply.content = editedContent;
                        if (widget.isResponseToResponse) {
                          database.updateResponseToResponse(
                            objectUserId: widget.parentPostAuthor!,
                            objectId: widget.parentPostId!,
                            responseId: widget.parentReplyId!,
                            update: editedReply.toMap(),
                            type: widget.isVideo ? VillageReplyType.video 
                            : widget.isStudy ? VillageReplyType.study
                            : VillageReplyType.post
                          );
                        } else {
                          database.updateResponse(
                            objectUserId: widget.parentPostAuthor!,
                            objectId: widget.parentPostId!,
                            update: editedReply.toMap(),
                            type: widget.isVideo ? VillageReplyType.video 
                              : widget.isStudy ? VillageReplyType.study
                              : VillageReplyType.post
                          );
                        }
                      } else {
                        VillagePost editedPost = widget.postReply;
                        editedPost.content = editedContent;
                        database.updateVillagePost(postId: editedPost.id!, update: editedPost.toMap());
                      }
                      widget.onUpdate?.call();
                      Navigator.pop(context);
                    }
                  ),
                ),
                Space(),
                Expanded(
                  child: CancelButton(onTap: () => Navigator.pop(context))
                )
              ],
            )
          )
        ],
      )
    );
  }
}