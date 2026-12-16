import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/objects/track_data.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_avatar.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_response_list.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/village_card_top_row.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_content.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_flex_bcast_row.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_media.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/original_post_deleted.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/sesh_program_bcast_view.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/village_post_fsp.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/gm_track_data_row.dart';

class VillageCardMainContent extends StatelessWidget {
  const VillageCardMainContent(
      {super.key,
      required this.post,
      required this.userInfo,
      required this.filterByUserId,
      required this.filterByDate,
      this.originalPost,
      this.originalPosterUserInfo,
      this.originalPostDeleted = false,
      this.isGrid = false,
      required this.isStarredTab,
      this.isSinglePostView = false,
      this.scrollController,
      required this.database,
      required this.currentUserId});

  final VillagePost post;
  final UserInfo userInfo;
  final Database database;
  final String currentUserId;
  final VillagePost? originalPost;
  final bool isStarredTab;
  final bool isGrid;
  final bool isSinglePostView;
  final UserInfo? originalPosterUserInfo;
  final bool originalPostDeleted;
  final ScrollController? scrollController;
  final Function(DateTime dateTime) filterByDate;
  final Function(String userId, String name) filterByUserId;

  @override
  Widget build(BuildContext context) {
    if (isGrid) {
      return _gridViewPostContant(context);
    } else if (isSinglePostView) {
      return SingleChildScrollView(controller: scrollController, child: _listViewPostContant());
    } else {
      return _listViewPostContant();
    }
  }

  Widget _gridViewPostContant(BuildContext context) {
    double width = MediaQuery.of(context).size.width / 2;

    bool isPostBcast = originalPost != null;
    bool isProgramBcast = post.programId != null;
    bool isSeshBcast = post.seshId != null;
    bool isVideoBcast = post.videoId != null;
    bool isStudyBcast = post.studyId != null;
    bool isNonPostBcast = (isProgramBcast || isSeshBcast || isVideoBcast || isStudyBcast) &&
        post.media.isEmpty &&
        post.trackData == null;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        if (isNonPostBcast)
          BcastView(
              userInfo: userInfo,
              bcastId: _getBcastId(isProgramBcast, isSeshBcast, isVideoBcast, isStudyBcast),
              currentUserId: currentUserId,
              isGrid: true,
              postContant: post.content,
              bcastType: _getBcastType(isProgramBcast, isSeshBcast, isVideoBcast, isStudyBcast),
              studyVideoAuthorId: post.studyVideoAuthorId),
        if (post.media.isNotEmpty)
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              VillageMedia(
                  currentUserInfo: userInfo,
                  media: post.media,
                  isGrid: isGrid,
                  isSend: post.isUploaded),
              if (post.trackData != null && (post.seshId != null || post.programId != null))
                FutureBuilder<List<TrackData>>(
                  future: database.fetchGroupTrackData(
                    seshOrProgramId: post.seshId ?? post.programId!,
                    isSesh: post.seshId != null,
                    activityId: post.id ?? '',
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return GMTrackDataRow(
                        trackData: post.trackData!,
                        showGroupAvg: true,
                        isSeshOrProgram: post.seshId != null || post.programId != null,
                      );
                    }
                    return GMTrackDataRow(
                      trackData: post.trackData!,
                      groupTrackData: snapshot.data,
                      showGroupAvg: true,
                      isSeshOrProgram: post.seshId != null || post.programId != null,
                    );
                  },
                ),
              if (post.trackData != null && (post.seshId == null && post.programId == null))
                GMTrackDataRow(trackData: post.trackData!, showGroupAvg: false),
            ],
          ),
        if (post.media.isEmpty && post.trackData != null)
          (post.seshId != null || post.programId != null)
              ? FutureBuilder<List<TrackData>>(
                  future: database.fetchGroupTrackData(
                    seshOrProgramId: post.seshId ?? post.programId!,
                    isSesh: post.seshId != null,
                    activityId: post.id ?? '',
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return GMTrackDataRow(
                        trackData: post.trackData!,
                        showGroupAvg: true,
                        isSeshOrProgram: true,
                      );
                    }
                    return GMTrackDataRow(
                      trackData: post.trackData!,
                      groupTrackData: snapshot.data,
                      showGroupAvg: true,
                      isSeshOrProgram: true,
                    );
                  },
                )
              : GMTrackDataRow(trackData: post.trackData!, showGroupAvg: false),
        InkWell(
          onTap: () {
            AppDialog.glassDialog(context,
                fullScreen: true,
                useSafeArea: false,
                content: VillagePostFSP(
                    post: post,
                    userInfo: userInfo,
                    filterByUserId: filterByUserId,
                    filterByDate: filterByDate,
                    isStarredTab: isStarredTab,
                    originalPost: originalPost,
                    originalPostDeleted: originalPostDeleted,
                    originalPosterUserInfo: originalPosterUserInfo));
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    VillageAvatar(
                        sourceUrl: userInfo.avatar,
                        userId: post.author,
                        size: Dimensions.MEDIUM_ICON_SIZE),
                    if (isStarredTab)
                      TappableIcon(Icons.star,
                          color: AppColors.secondaryAccent,
                          onTap: () => database.setVillagePostStarred(post.id!, isStarred: false))
                  ],
                ),
              ),
              if (post.media.isEmpty && post.content.isNotEmpty && !isNonPostBcast)
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                    width: width,
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(width: 2, color: AppColors.white)),
                      color: AppColors.offWhite,
                    ),
                    child: TextDisplay(
                        text: post.content,
                        fontColor: FontColor.primary,
                        fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: VillageFlexBcastRow(
              post: post,
              isGrid: true,
              isBcast: isPostBcast || originalPostDeleted,
              originalPost: originalPost),
        ),
      ],
    );
  }

  Column _listViewPostContant() {
    bool isPostBcast = originalPost != null;
    bool isProgramBcast = post.programId != null;
    bool isSeshBcast = post.seshId != null;
    bool isVideoBcast = post.videoId != null;
    bool isStudyBcast = post.studyId != null;

    ValueNotifier<VillagePost?> editPost = ValueNotifier<VillagePost?>(null);
    final ValueNotifier<bool> isEditPost = ValueNotifier<bool>(false);
    FocusNode? focusNode = FocusNode();

    bool isNonPostBcast = (isProgramBcast || isSeshBcast || isVideoBcast || isStudyBcast) &&
        post.media.isEmpty &&
        post.trackData == null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      VillageCardTopRow(
          focusNode: focusNode,
          editPost: editPost,
          isEditPost: isEditPost,
          userInfo: userInfo,
          post: post,
          isStarredTab: isStarredTab,
          database: database,
          filterByDate: filterByDate,
          filterByUserId: filterByUserId),
      if (post.content.isNotEmpty) VillageContent(post: post, checklist: userInfo.checklist!),
      if (post.content.isNotEmpty && post.media.isNotEmpty) Space(),
      if (post.content.isEmpty) Space(spacing: Spacing.small),
      if (isPostBcast) ...[
        VillageCardTopRow(
            focusNode: focusNode,
            editPost: editPost,
            isEditPost: isEditPost,
            userInfo: originalPosterUserInfo!,
            post: originalPost!,
            database: database,
            isStarredTab: isStarredTab,
            filterByDate: filterByDate,
            isBcast: true),
        if (originalPost?.content.isNotEmpty ?? false)
          VillageContent(post: originalPost!, isBcast: true, checklist: userInfo.checklist!),
        if (originalPost!.content.isNotEmpty && originalPost!.media.isNotEmpty) Space(),
        if (originalPost!.media.isNotEmpty)
          VillageMedia(
              currentUserInfo: userInfo, media: originalPost!.media, isSend: post.isUploaded),
      ],
      if (originalPostDeleted) OriginalPostDeleted(),
      if (isNonPostBcast)
        BcastView(
            userInfo: userInfo,
            bcastId: _getBcastId(isProgramBcast, isSeshBcast, isVideoBcast, isStudyBcast),
            currentUserId: currentUserId,
            bcastType: _getBcastType(isProgramBcast, isSeshBcast, isVideoBcast, isStudyBcast),
            studyVideoAuthorId: post.studyVideoAuthorId),
      if (post.media.isNotEmpty)
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            VillageMedia(
                currentUserInfo: userInfo,
                media: post.media,
                trackData: post.trackData,
                isSend: post.isUploaded),
            if (post.trackData != null && (post.seshId != null || post.programId != null))
              FutureBuilder<List<TrackData>>(
                future: database.fetchGroupTrackData(
                  seshOrProgramId: post.seshId ?? post.programId!,
                  isSesh: post.seshId != null,
                  activityId: post.id ?? '',
                ),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return GMTrackDataRow(
                      trackData: post.trackData!,
                      showGroupAvg: true,
                      isSeshOrProgram: post.seshId != null || post.programId != null,
                    );
                  }
                  return GMTrackDataRow(
                    trackData: post.trackData!,
                    groupTrackData: snapshot.data,
                    showGroupAvg: true,
                    isSeshOrProgram: post.seshId != null || post.programId != null,
                  );
                },
              ),
            if (post.trackData != null && (post.seshId == null && post.programId == null))
              GMTrackDataRow(trackData: post.trackData!, showGroupAvg: false),
          ],
        ),
      if (post.media.isEmpty && post.trackData != null)
        (post.seshId != null || post.programId != null)
            ? FutureBuilder<List<TrackData>>(
                future: database.fetchGroupTrackData(
                  seshOrProgramId: post.seshId ?? post.programId!,
                  isSesh: post.seshId != null,
                  activityId: post.id ?? '',
                ),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return GMTrackDataRow(
                      trackData: post.trackData!,
                      showGroupAvg: true,
                      isSeshOrProgram: true,
                    );
                  }
                  return GMTrackDataRow(
                    trackData: post.trackData!,
                    groupTrackData: snapshot.data,
                    showGroupAvg: true,
                    isSeshOrProgram: true,
                  );
                },
              )
            : GMTrackDataRow(trackData: post.trackData!, showGroupAvg: false),
      VillageFlexBcastRow(
          post: post, isBcast: isPostBcast || originalPostDeleted, originalPost: originalPost),
      Space(),
      ValueListenableBuilder(
          valueListenable: isEditPost,
          builder: (context, isEdit, _) {
            return VillageCardResponseListWrapper(
              editPost: editPost,
              isEditPost: isEditPost,
              focusNode: focusNode,
              type: VillageReplyType.post,
              parentPostAuthor: post.author,
              parentPostId: post.id!,
              onUploadResponse: () {},
              onDelete: () {},
              userInfo: userInfo,
              responseEnabled: post.responseEnabled,
              isSinglePost: isSinglePostView,
            );
          }
        )
    ]);
  }

  BcastType _getBcastType(
      bool isProgramBcast, bool isSeshBcast, bool isVideoBcast, bool isStudyBcast) {
    if (isProgramBcast) return BcastType.program;
    if (isSeshBcast) return BcastType.sesh;
    if (isVideoBcast) return BcastType.video;
    if (isStudyBcast) return BcastType.study;
    return BcastType.post;
  }

  String _getBcastId(bool isProgramBcast, bool isSeshBcast, bool isVideoBcast, bool isStudyBcast) {
    if (isProgramBcast) return post.programId!;
    if (isSeshBcast) return post.seshId!;
    if (isVideoBcast) return post.videoId!;
    if (isStudyBcast) return post.studyId!;
    return "";
  }
}


