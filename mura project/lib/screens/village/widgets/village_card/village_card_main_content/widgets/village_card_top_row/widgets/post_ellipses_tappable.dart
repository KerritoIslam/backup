import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/text_display.dart';

class PostEllipsesTappable extends StatelessWidget {
  const PostEllipsesTappable(
      {super.key, 
      required this.post,
      required this.userInfo,
      required this.isEditPost,
      required this.editPost,
      this.focusNode});

  final UserInfo userInfo;
  final VillagePost post;
  final ValueNotifier<bool> isEditPost;
  final ValueNotifier<VillagePost?> editPost;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    final bool belongsToUser = post.author == userModel.userId;

    bool showDelete = post.datetime.isAfter(DateTime.now().subtract(AppConstants.postdeleteWindow));
    bool showEdit = post.datetime.isAfter(DateTime.now().subtract(AppConstants.posteditWindow));
    return ValueListenableBuilder(
      valueListenable: isEditPost,
      builder: (context, item, _) {
        return OptionsMenu(
          listItems: [
            if (belongsToUser && showEdit)
              OptionsMenuItem(
                text: TextDisplay(
                    text: AppLanguage.edit, fontColor: FontColor.primary, fontSize: FontSize.large),
                icon: Icons.edit,
                onTap: () {
                  Navigator.pop(context);
                  isEditPost.value = !isEditPost.value;
                  editPost.value = post;
                  FocusScope.of(context).requestFocus(focusNode);
                },
                isLast: false,
              ),
              OptionsMenuItem(
                text: post.isStarred
                    ? TextDisplay(
                        text: AppLanguage.unstarVillagePost,
                        fontColor: FontColor.primary,
                        fontSize: FontSize.large)
                    : TextDisplay(
                        text: AppLanguage.starVillagePost,
                        fontColor: FontColor.primary,
                        fontSize: FontSize.large),
                icon: Icons.star,
                onTap: () {
                  database.setVillagePostStarred(post.id!, isStarred: !post.isStarred);
                  post.isStarred = !post.isStarred;
                  Navigator.pop(context);
                },
                isLast: false,
              ),
            if (!belongsToUser) ...[
              OptionsMenuItem(
                text: TextDisplay(
                    text: AppLanguage.vanish, fontColor: FontColor.primary, fontSize: FontSize.large),
                icon: Icons.visibility_off_outlined,
                onTap: () {
                  database.vanishVillagePost(postId: post.id!);
                  Navigator.pop(context);
                },
                isLast: false,
              ),
              OptionsMenuItem(
                text: TextDisplay(
                    text: AppLanguage.disbelieve, fontColor: FontColor.primary, fontSize: FontSize.large),
                icon: Icons.no_accounts,
                onTap: () {
                  database.disbelieveUser(userIdToDisbelieve: post.author);
                  database.vanishVillagePost(postId: post.id!);
                  Navigator.pop(context);
                  AppMethods.showToast(context, message: AppLanguage.removeBeliever);
                },
                isLast: false,
              ),
            ],
            if (belongsToUser && showDelete)
              OptionsMenuItem(
                text: TextDisplay(
                    text: AppLanguage.delete, fontColor: FontColor.primary, fontSize: FontSize.large),
                icon: Icons.delete,
                iconColor: Colors.red,
                onTap: () {
                  database.deleteVillagePost(
                      postId: post.id!, originalPostId: post.originalPost, shareId: post.shareId);
                  Navigator.pop(context);
                },
                isLast: true,
              ),
            if (!belongsToUser)
              OptionsMenuItem(
                text: TextDisplay(
                    text: AppLanguage.report, fontColor: FontColor.primary, fontSize: FontSize.large),
                icon: Icons.flag,
                onTap: () {
                    Navigator.pop(context);
                    launchReportDialog(context,
                        itemId: post.id!,
                        reportSourceType: ReportSourceType.villagePost,
                        onDone: () {
                          post.reports.add(userModel.userId);
                          database.updateVillagePost(postId: post.id!, update: post.toMap());
                    });
                },
                isLast: true,
              ),
          ],
        );
      }
    );
  }
}
