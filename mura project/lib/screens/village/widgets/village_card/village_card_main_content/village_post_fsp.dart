import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/village_card_main_content.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_response_list.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';

class VillagePostFSP extends StatelessWidget {
  const VillagePostFSP(
      {super.key,
      this.post,
      this.userInfo,
      this.filterByUserId,
      this.filterByDate,
      this.originalPost,
      this.originalPosterUserInfo,
      this.isStarredTab = false,
      this.originalPostDeleted = false,
      this.isNavigation = false,
      this.postId,
      this.userId,
      this.showReplySpu = false,
      this.responseId});

  final VillagePost? post;
  final String? userId;
  final bool isNavigation;
  final String? postId;
  final bool showReplySpu;
  final UserInfo? userInfo;
  final VillagePost? originalPost;
  final bool isStarredTab;
  final UserInfo? originalPosterUserInfo;
  final bool originalPostDeleted;
  final String? responseId;
  final Function(DateTime dateTime)? filterByDate;
  final Function(String userId, String name)? filterByUserId;

  @override
  Widget build(BuildContext context) {
    final database = Database(userId: userId ?? "");
    if (postId == null && !isNavigation) {
      return VillagePostFSPContent(
          post: post!,
          userInfo: userInfo!,
          filterByUserId: filterByUserId,
          filterByDate: filterByDate,
          isStarredTab: isStarredTab,
          originalPost: originalPost,
          showReplySpu: showReplySpu,
          responseId: responseId,
          originalPostDeleted: originalPostDeleted,
          originalPosterUserInfo: originalPosterUserInfo);
    }
    return Material(
      color: AppColors.transparent,
      child: GlassContainer(
        rounding: BorderRadius.zero,
        noGradient: true,
        child: DatabaseWidget(
            databaseCall: database.getVillagePostStream(postId: postId!),
            pageGenerator: (Map<String, dynamic> rawData) {
              final post = VillagePost.fromMap(rawData);
              if (postId!.contains(AppConstants.databaseAddressDelimeter)) {
                post.id =
                    postId!.split(AppConstants.databaseAddressDelimeter)[1];
              } else {
                post.id = postId;
              }
              bool isBcastedPost =
                  post.bcastType == BcastType.post && post.originalPost != null;
              return DatabaseWidget(
                  databaseCall: database.downloadUserInfo(userId: post.author),
                  pageGenerator: (rawMap) {
                    final userInfo = UserInfo.fromMap(rawMap);
                    return !isBcastedPost
                        ? VillagePostFSPContent(
                            post: post,
                            userInfo: userInfo,
                            showReplySpu: showReplySpu,
                            responseId: responseId)
                        : DatabaseWidget(
                            databaseCall: database.getVillagePostStream(postId: post.originalPost!),
                            pageGenerator: (rawPostData) {
                              final originalPost = VillagePost.fromMap(rawPostData);
                              if (post.originalPost!.contains(AppConstants.databaseAddressDelimeter)) {
                                originalPost.id = post.originalPost!.split(AppConstants.databaseAddressDelimeter)[1];
                              } else {
                                originalPost.id = post.originalPost;
                              }
                              return DatabaseWidget(
                                  databaseCall: database.downloadUserInfo(userId: originalPost.author),
                                  pageGenerator: (rawUserMap) {
                                    final originalUserInfo = UserInfo.fromMap(rawUserMap);
                                    return VillagePostFSPContent(
                                        post: post,
                                        userInfo: userInfo,
                                        originalPost: originalPost,
                                        originalPosterUserInfo: originalUserInfo,
                                        showReplySpu: showReplySpu,
                                        responseId: responseId);
                                  },
                                  downloadMethod: DownloadMethod.future);
                            },
                            downloadMethod: DownloadMethod.stream);
                  },
                  downloadMethod: DownloadMethod.future);
            },
            downloadMethod: DownloadMethod.stream),
      ),
    );
  }
}

class VillagePostFSPContent extends StatefulWidget {
  const VillagePostFSPContent({
    super.key,
    required this.post,
    required this.userInfo,
    this.filterByUserId,
    this.filterByDate,
    this.originalPost,
    this.originalPosterUserInfo,
    this.isStarredTab = false,
    this.originalPostDeleted = false,
    this.showReplySpu = false,
    this.responseId,
  });

  final VillagePost post;
  final UserInfo userInfo;
  final VillagePost? originalPost;
  final bool isStarredTab;
  final UserInfo? originalPosterUserInfo;
  final bool originalPostDeleted;
  final bool showReplySpu;
  final String? responseId;
  final Function(DateTime dateTime)? filterByDate;
  final Function(String userId, String name)? filterByUserId;

  @override
  State<VillagePostFSPContent> createState() => _VillagePostFSPState();
}

class _VillagePostFSPState extends State<VillagePostFSPContent> {
  late final ScrollController scrollController;
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  bool canExit = false;

  @override
  void initState() {
    scrollController = ScrollController();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _viewBuiltCompleter.complete());
    super.initState();
  }

  @override
  void didChangeDependencies() {
    _viewBuiltCompleter.future.then((_) =>
        Future.delayed(Duration(seconds: 1)).then((_) {
          VillageReply parentreply = VillageReply.fromMap({});
          parentreply.id = widget.responseId;
          if (widget.showReplySpu) {
            SlidingPopUp.slidingPopUpBottom(context,
              height: SlidingPopUpHeight.half,
              child: Expanded(
                child: VillageCardResponseList(
                  showAllPopup: true,
                  parentPostId: widget.post.id!,
                  parentReply: parentreply,
                  isPost: true,
                  isResponseToResponse: true,
                  isVideo: false,
                  isStudy: false,
                  parentPostAuthor: widget.post.author,
                  parentPostAuthorUserInfo: widget.userInfo,
                  checklist: widget.userInfo.checklist!,
                )));
          }
        }));
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return Listener(
      onPointerMove: (event) {
        if (scrollController.offset <= 0.0 && event.delta.dy > 3) {
          if (canExit) {
            Navigator.pop(context);
          } else {
            canExit = true;
            Future.delayed(Duration(seconds: 5), () => canExit = false);
          }
        }
      },
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: VillageCardMainContent(
                  post: widget.post,
                  userInfo: widget.userInfo,
                  database: database,
                  currentUserId: userModel.userId,
                  filterByUserId: widget.filterByUserId ?? (_, __) {},
                  filterByDate: widget.filterByDate ?? (_) {},
                  isStarredTab: widget.isStarredTab,
                  originalPost: widget.originalPost,
                  isSinglePostView: true,
                  scrollController: scrollController,
                  originalPostDeleted: widget.originalPostDeleted,
                  originalPosterUserInfo: widget.originalPosterUserInfo),
            ),
          ],
        ),
      ),
    );
  }
}