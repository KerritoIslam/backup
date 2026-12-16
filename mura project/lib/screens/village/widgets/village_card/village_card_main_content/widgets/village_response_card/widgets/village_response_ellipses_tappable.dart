import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
// import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/post_edit_dialog.dart'; // deprecated
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

class VillageResponseEllipsesTappable extends StatelessWidget {
  const VillageResponseEllipsesTappable(
      {super.key,
      required this.reply,
      required this.userInfo,
      required this.parentPostId,
      this.parentReply,
      this.isResponseToResponse = false,
      this.isVideo = false,
      this.parentPostAuthor,
      required this.iconSize,
      this.isStudy = false,
      this.isQuestion = false,
      this.isResponseQuestion = false,
      required this.onDelete,
      required this.onUpdate,
      required this.onReport,
      required this.isEditPostReply,
      required this.editPostReply,
      required this.isEditResponseToResponse,
      required this.editResponseToResponse,
      required this.focusNode});

  final VillageReply reply;
  final UserInfo userInfo;
  final String parentPostId;
  final VillageReply? parentReply;
  final bool isResponseToResponse;
  final bool isVideo;
  final String? parentPostAuthor;
  final double iconSize;
  final bool isStudy;
  final bool isQuestion;
  final Function(String) onDelete;
  final VoidCallback? onUpdate;
  final VoidCallback onReport;
  final bool isResponseQuestion;
  final ValueNotifier<bool> isEditPostReply;
  final ValueNotifier<VillageReply?> editPostReply;
  final ValueNotifier<bool> isEditResponseToResponse;
  final ValueNotifier<VillageReply?> editResponseToResponse;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    bool showDelete = reply.updatedatetime?.isAfter(DateTime.now().subtract(AppConstants.deleteWindow)) ?? true;
    bool showEdit = reply.updatedatetime?.isAfter(DateTime.now().subtract(AppConstants.editWindow)) ?? true;
    Database database = Database(userId: userModel.userId);
    final bool belongsToUser = reply.author == userModel.userId;
    return (belongsToUser && showDelete)? OptionsMenu(
      customChild: Stack(
        children: [
          Transform.scale(
            scaleY: 1,
            scaleX: isQuestion && (isVideo || isStudy) ? 0.99 : 1,
            child: Icon(
              MdiIcons.pencil,
              size: Dimensions.SMALL_ICON_SIZE,
              shadows:const [ Shadow(color: AppColors.responseCard)],
              color: isQuestion || isResponseQuestion && (isVideo || isStudy) ? AppColors.responseCard : AppColors.white,
            ),
          ),
        ],
      ),
      listItems: [
        if (belongsToUser) ...[
          if(showEdit)
            OptionsMenuItem(
              text: TextDisplay(
                  text: AppLanguage.edit, fontColor: FontColor.primary, fontSize: FontSize.large),
              icon: Icons.edit,
              onTap: () {
                if (isResponseToResponse) {
                  isEditResponseToResponse.value = !isEditResponseToResponse.value;
                  editResponseToResponse.value = reply;
                } else {
                  isEditPostReply.value = !isEditPostReply.value;
                  editPostReply.value = reply;  
                }
                Navigator.pop(context);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  FocusScope.of(context).requestFocus(focusNode);
                }); 
                // launchPostReplyEditDialog(context,
                //   postReply: reply,
                //   isReply: true,
                //   userInfo: userInfo,
                //   parentPostId: parentPostId,
                //   parentReplyId: parentReply?.id,
                //   isResponseToResponse: isResponseToResponse,
                //   isVideo: isVideo,
                //   parentPostAuthor: parentPostAuthor,
                //   isStudy: isStudy,
                //   onUpdate: onUpdate);
              },
              isLast: false,
            ),
          if(showDelete)
            OptionsMenuItem(
              text: TextDisplay(
                  text: AppLanguage.delete, fontColor: FontColor.primary, fontSize: FontSize.large),
              icon: Icons.delete,
              iconColor: Colors.red,
              onTap: () async {
                Navigator.pop(context);
                if (isResponseToResponse) {
                  database.deleteResponseToResponse(
                      objectUserId: parentPostAuthor!,
                      objectId: parentPostId,
                      responseId: parentReply!.id!,
                      responseToResponseId: reply.id!,
                      type: isVideo
                          ? VillageReplyType.video
                          : isStudy
                              ? VillageReplyType.study
                              : VillageReplyType.post);
                } else {
                  await database.deleteResponse(
                      objectUserId: parentPostAuthor!,
                      objectId: parentPostId,
                      responseId: reply.id!,
                      type: isVideo
                          ? VillageReplyType.video
                          : isStudy
                              ? VillageReplyType.study
                              : VillageReplyType.post);
                }
                onDelete(reply.id!);
              },
              isLast: true,
            ),
        ],
        if (!belongsToUser)
          OptionsMenuItem(
            text: TextDisplay(
                text: AppLanguage.report, fontColor: FontColor.primary, fontSize: FontSize.large),
            icon: Icons.flag,
            onTap: () {
              Navigator.pop(context);
              onReport();
            },
            isLast: true,
          ),
      ],
    ) : SizedBox.shrink();
  }
}
