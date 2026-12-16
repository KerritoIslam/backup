import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/storage.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_avatar.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_area_of_expertise.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_author_name.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_cert_ver_icon.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_ellipses_tappable.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_time.dart';
import 'package:mura/widgets/options_menu.dart';
import 'package:mura/widgets/space.dart' as space;
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';

class VillageCardTopRow extends StatelessWidget {
  const VillageCardTopRow({
    super.key,
    required this.userInfo,
    required this.post,
    this.filterByUserId,
    required this.filterByDate,
    required this.database,
    required this.isStarredTab,
    this.isBcast = false,
    required this.isEditPost,
    required this.editPost,
    this.focusNode,
  });

  final UserInfo userInfo;
  final VillagePost post;
  final bool isBcast;
  final Database database;
  final bool isStarredTab;
  final Function(DateTime dateTime) filterByDate;
  final ValueNotifier<bool> isEditPost;
  final ValueNotifier<VillagePost?> editPost;
  final FocusNode? focusNode;
  final Function(String userId, String name)? filterByUserId;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return Container(
      margin: EdgeInsets.only(top: isBcast ? Dimensions.SLIM_MARGIN : 0),
      decoration: isBcast ? 
        BoxDecoration(
          border: Border(top: BorderSide(width: 1, color: AppColors.white))
        ) : null,
      child: Padding(
        padding: EdgeInsets.only(
          right: post.isStarred ? Dimensions.THIN_MARGIN : isBcast ? Dimensions.LARGE_MARGIN : Dimensions.SLIM_MARGIN,
          left: isBcast ? Dimensions.LARGE_MARGIN : Dimensions.SLIM_MARGIN,
          top: isBcast ? Dimensions.THIN_MARGIN : 0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VillageAvatar(sourceUrl: userInfo.avatar, userId: post.author, size: isBcast ? 35 : 45),
            space.Space(spacing: space.Spacing.small),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PostAuthorName(userInfo: userInfo, isBcast: isBcast, onTap: (name) => filterByUserId?.call(post.author, name)),
                        PostCertVerIcon(userInfo: userInfo, isBcast: isBcast,iconSize: 19,),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              PostTime(post: post, filterByDate: filterByDate),
                              if (isStarredTab) ...[
                                TappableIcon(
                                  Icons.star,
                                  color: AppColors.secondaryAccent,
                                  onTap: () => database.setVillagePostStarred(post.id!, isStarred: false))
                              ] else ...[
                                if (!isBcast) ...[
                                  if (post.isUploaded)
                                    PostEllipsesTappable(
                                      post: post, 
                                      userInfo: userInfo, 
                                      isEditPost: isEditPost, 
                                      editPost: editPost,
                                      focusNode: focusNode,)
                                  else if (post.hasError)
                                    OptionsMenu(
                                      customChild: Icon(Icons.info, color: AppColors.red),
                                      listItems: [
                                        OptionsMenuItem(
                                          text: TextDisplay(text: AppLanguage.tryAgainButton),
                                          onTap: () async {
                                            Navigator.pop(context);
                                            List<Map<String, dynamic>> media = [];
                                            if (post.media.isNotEmpty) {
                                              media = await Storage.uploadVillageMedia(userId: post.author, media: post.media);
                                              if (media.length != post.media.length) {
                                                post.hasError = true;
                                                return database.updateVillagePost(postId: post.id ?? "", update: post.toMap());
                                              }
                                              post.media = media;
                                            }
                                            post.isUploaded = true;
                                            post.hasError = false;

                                            database.updateVillagePost(postId: "${post.author}${AppConstants.databaseAddressDelimeter}${post.id}", update: post.toMap());
                                          },
                                          isLast: false),
                                        OptionsMenuItem(
                                          text: TextDisplay(text: AppLanguage.delete),
                                          onTap: () {
                                            Navigator.pop(context);
                                            database.deleteVillagePost(
                                                postId: post.id!, originalPostId: post.originalPost, shareId: post.shareId);
                                          },
                                          isLast: true),
                                      ],
                                    ),
                                  if (!post.isUploaded) ...[
                                    space.Space(spacing: space.Spacing.small),
                                    Container(
                                      width: 20,
                                      height: 20,
                                      margin: EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.5),
                                      child: CircularProgressIndicator(strokeWidth: 3)),
                                  ],
                                ]
                                else space.Space(spacing: space.Spacing.large),
                              ]
                            ]
                          )
                        )
                      ]
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PostAreaOfExpertise(userInfo: userInfo, isBcast: isBcast,)
                      ]
                    ),
                  ]
              ),
            ),
          ]
        )
      )
    );
  }
}