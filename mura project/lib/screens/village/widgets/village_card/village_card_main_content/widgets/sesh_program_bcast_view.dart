import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/upcoming_tab_content/widgets/delete_private_upcoming_faved.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_list_grid_view/study_view.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/video_view.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/original_post_deleted.dart';
import 'package:mura/widgets/program/program_view.dart';
import 'package:mura/widgets/sesh/sesh_view.dart';
import 'package:mura/widgets/show_more_text_by_line.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class BcastView extends StatefulWidget {
  const BcastView({
    super.key,
    required this.bcastId,
    required this.currentUserId,
    required this.bcastType,
    required this.userInfo,
    this.studyVideoAuthorId,
    this.isGrid = false,
    this.postContant,
  });

  final String bcastId;
  final String currentUserId;
  final BcastType bcastType;
  final bool isGrid;
  final String? postContant;
  final String? studyVideoAuthorId;
  final UserInfo userInfo;
  @override
  State<BcastView> createState() => _BcastViewState();
}

class _BcastViewState extends State<BcastView> {
  late Database database;
  // late Future _userFuture;

  @override
  void initState() {
    database = Database(userId: widget.currentUserId);
    //_userFuture = database.downloadCurrentUserInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    return FutureBuilder<DocumentSnapshot>(
      future: _getFuture,
      builder: (context, snapshot) {
        if (snapshot.data?.data() == null) return OriginalPostDeleted(type: widget.bcastType);
        return SizedBox(
          height: widget.isGrid ? width : null,
          width: widget.isGrid ? width / 2 : width,
          child: _getView(snapshot.data!.data() as Map<String, dynamic>));
      },
    );
  }

  Future<DocumentSnapshot>? get _getFuture {
    switch (widget.bcastType) {
      case BcastType.program:
        return database.downloadProgram(widget.bcastId);
      case BcastType.sesh:
        return database.downloadSesh(widget.bcastId);
      case BcastType.video:
        return widget.studyVideoAuthorId != null
          ? database.downloadVideo(videoId: widget.bcastId, videoUserId: widget.studyVideoAuthorId!)
          : null;
      case BcastType.study:
        return widget.studyVideoAuthorId != null
          ? database.downloadStudy(studyId: widget.bcastId, studyUserId: widget.studyVideoAuthorId!)
          : null;
      default:
        return null;
    }
  }

  Widget _getView(Map<String, dynamic> rawData) {
    switch (widget.bcastType) {
      case BcastType.program:
        Program program = Program.fromMap(rawData);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProgramView(
                  program: program,
                  userInfo: widget.userInfo,
                  isBcast: true,
                  checklist: widget.userInfo.checklist!,
                ),
                if (widget.postContant != null)
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                      width: MediaQuery.sizeOf(context).width,
                      decoration: BoxDecoration(
                        border: Border(
                            bottom:
                                BorderSide(width: 2, color: AppColors.white)),
                        color: AppColors.offWhite,
                      ),
                      child: TextDisplay(
                          text: widget.postContant!,
                          fontColor: FontColor.primary,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        );
      case BcastType.sesh:
        Sesh sesh = Sesh.fromMap(rawData);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isGrid)
                  SizedBox(height: Dimensions.MEDIUM_ICON_SIZE),
                SeshView(
                  sesh: sesh,
                  isBcast: true,
                  onTagClick: (value) => {},
                  onTap: () {},
                  checklist: widget.userInfo.checklist!,
                ),
                if (widget.postContant != null)
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                      width: MediaQuery.sizeOf(context).width,
                      decoration: BoxDecoration(
                        border: Border(
                            bottom:
                                BorderSide(width: 2, color: AppColors.white)),
                        color: AppColors.offWhite,
                      ),
                      child: TextDisplay(
                          text: widget.postContant!,
                          fontColor: FontColor.primary,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        );
      case BcastType.video:
        Video video = Video.fromMap(rawData);
        if (video.isPrivate) {
          return DeletedPrivateUpcomingFaved(
              isVillage: true,
              faveId: video.id ?? '',
              database: database,
              object: AppConstants.video,
              isPrivate: true);
        }
        return Column(
          children: [
            VideoView(
                video: video,
                isBcast: true,
                userInfo: widget.userInfo,
                layout: widget.isGrid
                    ? ProfileVideoStudysLayout.grid
                    : ProfileVideoStudysLayout.list),
            Container(
              padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
              width: MediaQuery.of(context).size.width,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TappableText(
                    text:
                        video.title.isEmpty ? AppLanguage.noTitle : video.title,
                    fontWeight: FontWeight.bold,
                    overflow: TextOverflow.ellipsis,
                    onTap: () => Navigation.openProfile(context,
                        userId: widget.studyVideoAuthorId!, startPageIndex: 3),
                  ),
                  TextDisplay(
                    text: "${video.views} ${AppLanguage.views.toLowerCase()}",
                  )
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
              child: ShowMoreTextDisplayByNumLines(
                  fullText: video.description,
                  startMaxLines: 1,
                  fontSize: FontSize.normalPlus,
                  retractable: true,
                  moreTextFontSize: FontSize.small),
            ),
          ],
        );
      case BcastType.study:
        StudyPost study = StudyPost.fromMap(rawData);
        if (study.isPrivate) {
          return DeletedPrivateUpcomingFaved(
              isVillage: true,
              faveId: study.id ?? '',
              database: database,
              object: AppConstants.study,
              isPrivate: true);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StudyView(
              userInfo: widget.userInfo,
              post: study,
              isBcast: true,
              isInGridView: true,
              isLocked: false,
            ),
          ],
        );
      default:
        return Container();
    }
  }
}
