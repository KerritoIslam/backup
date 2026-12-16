import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/village_card_main_content.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';

import '../../../../objects/village_post.dart';

class VillagePostCard extends StatelessWidget {
  const VillagePostCard(
      {super.key,
      required this.post,
      required this.isGrid,
      required this.filterByUserId,
      required this.filterByDate,
      this.isStarredTab = false,
      required this.database,
      required this.currentUserId});
  final VillagePost post;
  final bool isGrid;
  final bool isStarredTab;
  final Function(DateTime dateTime) filterByDate;
  final Function(String userId, String name) filterByUserId;
  final Database database;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: isGrid ? EdgeInsets.zero : EdgeInsets.symmetric(vertical: Dimensions.THIN_MARGIN),
      child: GlassContainer(
        width: MediaQuery.of(context).size.width,
        child: post.bcastType != BcastType.post
            ? _nonBcastedPost
            : _bcastedPost,
      ),
    );
  }

  Widget get _nonBcastedPost => DatabaseWidget(
      databaseCall: database.downloadUserInfo(userId: post.author),
      downloadMethod: DownloadMethod.future,
      pageGenerator: (rawMap) {
        UserInfo userInfo = UserInfo.fromMap(rawMap);
        return VillageCardMainContent(
            post: post,
            database: database,
            currentUserId: currentUserId,
            isStarredTab: isStarredTab,
            filterByDate: filterByDate,
            filterByUserId: filterByUserId,
            isGrid: isGrid,
            userInfo: userInfo);
      });

  Widget get _bcastedPost => FutureBuilder<DocumentSnapshot>(
      future: database.downloadUserInfo(userId: post.author),
      builder: (context, snapshot) {
        UserInfo userInfoData = snapshot.data?.data() == null
            ? UserInfo()
            : UserInfo.fromSnapshot(snapshot.data!, userId: snapshot.data!.id);
        return DatabaseWidget(
          databaseCall: database.getVillagePostStream(postId: post.originalPost!),
          assignId: true,
          pageGenerator: (rawData) {
            if (rawData.isEmpty) {
              return VillageCardMainContent(
                post: post,
                database: database,
                currentUserId: currentUserId,
                userInfo: userInfoData,
                isStarredTab: isStarredTab,
                filterByDate: filterByDate,
                filterByUserId: filterByUserId,
                isGrid: isGrid,
                originalPostDeleted: true);
            }
            VillagePost originalPost = VillagePost.fromMap(rawData);
            return FutureBuilder<DocumentSnapshot>(
              future: database.downloadUserInfo(userId: originalPost.author),
              builder: (context, snapshot) {
                final UserInfo originalPosterUserInfo = snapshot.data?.data() == null
                  ? UserInfo()
                  : UserInfo.fromSnapshot(snapshot.data!, userId: snapshot.data!.id);
                return VillageCardMainContent(
                  post: post,
                  database: database,
                  currentUserId: currentUserId,
                  userInfo: userInfoData,
                  isStarredTab: isStarredTab,
                  filterByDate: filterByDate,
                  filterByUserId: filterByUserId,
                  originalPost: originalPost,
                  isGrid: isGrid,
                  originalPosterUserInfo: originalPosterUserInfo);
            });
          },
          downloadMethod: DownloadMethod.stream);
      });     
}
