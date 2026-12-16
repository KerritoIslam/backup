import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_response_list.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/main_screen_content/main_screen_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/profile_video_dialog/profile_video_dialog_content.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/widgets/description_date.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/widgets/icon_row.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/video_view/widgets/title_views_row.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_list_grid_view/study_video_ellipses_tappable.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/youtube_video_player/youtube_video_player.dart';

class VideoView extends StatelessWidget {
  const VideoView({
    super.key,
    required this.video,
    this.layout = ProfileVideoStudysLayout.list,
    this.onDelete,
    this.onFaved,
    this.isFaved = false,
    this.onRemoveFromProgram,
    this.onAddToProgram,
    this.isProgram = false,
    this.isBcast = false,
    required this.userInfo,
    this.onVideoStudyUpload,
    this.isLocked = false,
    this.onTapHelpful,
    this.onTapUnHelpful,
    this.onTapFave,
    this.onTapBcast,
    this.onTapReport,
    this.rebuild = false,
    this.afterRebuild,
    this.programsList,
    this.index,
  });

  final Video video;
  final ProfileVideoStudysLayout layout;
  final VoidCallback? onDelete;
  final Function(bool)? onFaved;
  final bool isFaved;
  final VoidCallback? onRemoveFromProgram;
  final VoidCallback? onAddToProgram;
  final bool isProgram;
  final bool isBcast;
  final UserInfo userInfo;
  final Function(Video)? onVideoStudyUpload;
  final bool isLocked;
  final VoidCallback? onTapHelpful;
  final VoidCallback? onTapUnHelpful;
  final VoidCallback? onTapFave;
  final VoidCallback? onTapBcast;
  final VoidCallback? onTapReport;
  final bool rebuild;
  final VoidCallback? afterRebuild;
  final List<Program>? programsList;
  final int? index;

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    bool userIsCreator = userModel.userId == video.author;
    return Builder(
      builder: (BuildContext context) {
        return _videoPlayer(
            context: context,
            onDoubleTap: () => _onDoubleTap(
                context,
                _videoPlayer(
                    context: context,
                    fullScreen: true,
                    userIsCreator: userIsCreator,
                    userModel: userModel,
                    database: database)),
            userIsCreator: userIsCreator,
            userModel: userModel,
            database: database);
      },
    );
  }

  Widget _videoPlayer(
      {required BuildContext context,
      VoidCallback? onDoubleTap,
      bool fullScreen = false,
      required bool userIsCreator,
      required UserModel userModel,
      required Database database}) {
    
    final ValueNotifier<bool> isEditPost = ValueNotifier<bool>(false);
    final FocusNode focusNode = FocusNode();

    return layout == ProfileVideoStudysLayout.list
        ? Column(children: [
            if (fullScreen) ...[
              Expanded(
                  child: _appPlayer(
                      context: context,
                      onDoubleTap: onDoubleTap,
                      fullScreen: fullScreen,
                      userIsCreator: userIsCreator,
                      userModel: userModel,
                      database: database))
            ] else ...[
              _appPlayer(
                  context: context,
                  onDoubleTap: onDoubleTap,
                  fullScreen: fullScreen,
                  userIsCreator: userIsCreator,
                  userModel: userModel,
                  database: database)
            ],
            if (!isBcast && !fullScreen) ...[
              VideoViewTitleViewsRow(video: video),
              VideoViewDescriptionDate(video: video),
              Space(),
              _iconRow(fullScreen, userModel, userIsCreator),
              Space(),
              if (!isLocked)
                VillageCardResponseListWrapper(
                  focusNode: focusNode,
                  isEditPost: isEditPost,
                  type: VillageReplyType.video,
                  parentPostAuthor: video.author,
                  parentPostId: video.id!,
                  onUploadResponse: () {},
                  onDelete: () {},
                  userInfo: userInfo
                ),
              Space()
            ],
          ])
        : fullScreen
            ? _appPlayer(
                context: context,
                onDoubleTap: onDoubleTap,
                fullScreen: fullScreen,
                userIsCreator: userIsCreator,
                userModel: userModel,
                database: database,
              )
            : Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                      index == null || index! % 2 == 0
                          ? Dimensions.THIN_MARGIN
                          : Dimensions.THIN_MARGIN / 2,
                      0,
                      index == null || index! % 2 == 0
                          ? Dimensions.THIN_MARGIN / 2
                          : Dimensions.THIN_MARGIN,
                      Dimensions.THIN_MARGIN),
                  child: _appPlayer(
                    context: context,
                    onDoubleTap: onDoubleTap,
                    fullScreen: fullScreen,
                    userIsCreator: userIsCreator,
                    userModel: userModel,
                    database: database,
                  ),
                ),
              );
  }

  Widget _appPlayer(
      {required BuildContext context,
      VoidCallback? onDoubleTap,
      bool fullScreen = false,
      required bool userIsCreator,
      required UserModel userModel,
      required Database database}) {
    int gridRowCount = layout == ProfileVideoStudysLayout.list ? 1 : 2;
    final aspectRatio = video.aspectRatio;
    return RotatedBox(
      quarterTurns: fullScreen && aspectRatio > 1 ? 1 : 0,
      child: YTVideoPlayer(
        sourceUrl: video.sourceUrl,
        videoSource: MediaSourceType.web,
        width: fullScreen
            ? aspectRatio > 1
                ? MediaQuery.of(context).size.height
                : MediaQuery.of(context).size.width
            : layout == ProfileVideoStudysLayout.grid
                ? MediaQuery.of(context).size.width / (gridRowCount)
                : MediaQuery.of(context).size.width,
        height: fullScreen
            ? aspectRatio > 1
                ? MediaQuery.of(context).size.width
                : MediaQuery.of(context).size.width / aspectRatio
            : layout == ProfileVideoStudysLayout.grid
                ? MediaQuery.of(context).size.width / gridRowCount
                : aspectRatio > 1
                    ? MediaQuery.of(context).size.width * AppConstants.horizontalVillageAspectRatio
                    : MediaQuery.of(context).size.width * AppConstants.verticalVillageAspectRatio,
        ellipseChild: isBcast ||
                !userIsCreator ||
                layout == ProfileVideoStudysLayout.grid ||
                fullScreen
            ? null
            : _optionsEllipse(context),
        isVillage: isBcast,
        onDoubleTap: onDoubleTap,
        fullScreen: fullScreen,
        video: video,
        isLocked: isLocked,
        iconRow: _iconRow(fullScreen, userModel, userIsCreator),
        gridView: layout == ProfileVideoStudysLayout.grid,
        rebuild: rebuild,
        afterRebuild: afterRebuild,
        programsList: programsList,
        currentUserInfo: userInfo,
      ),
    );
  }

  _onDoubleTap(context, Widget widget) =>
      AppDialog.glassDialog(context, content: widget, fullScreen: true);

  Widget _optionsEllipse(BuildContext context) => VideoStudyViewEllipsesTappable(
        postVideo: video,
        reloadPage: () {},
        onEdit: () {
          SlidingPopUp.slidingPopUpBottom(context,
              height: SlidingPopUpHeight.medium,
              title: AppLanguage.editVideo,
              child: ProfileVideoDialogContent(
                  video: video,
                  onDone: (Video video) => onVideoStudyUpload!(video),
                  userInfo: userInfo,));
        },
        onDelete: onDelete!,
        onFaved: onFaved!,
        onAddToProgram: onAddToProgram,
        isFaved: isFaved,
        onRemoveFromProgram: onRemoveFromProgram,
        isProgram: isProgram,
        userInfo: userInfo,
      );

  // All the state variables are passed into the icon row because it opens in a pop-up
  Widget _iconRow(bool fullScreen, UserModel userModel, bool userIsCreator) => VideoViewIconRow(
        video: video,
        profileUsersInfo: userInfo,
        userVotedHelpful: video.helpfulVotes!.contains(userModel.userId),
        helpfulCount: video.helpfulVotes!.length,
        userVotedUnHelpful: video.unHelpfulVotes!.contains(userModel.userId),
        unHelpfulCount: video.unHelpfulVotes!.length,
        userFaved: video.faves!.contains(userModel.userId),
        favedCount: video.faves!.length,
        userBcasted: video.bcasts!.contains(userModel.userId),
        bcastedCount: video.bcasts!.length,
        onTapHelpful: () => onTapHelpful?.call(),
        onTapUnHelpful: () => onTapUnHelpful?.call(),
        onTapFave: () => onTapFave?.call(),
        onTapBcast: () => onTapBcast?.call(),
        fullScreenManagement: fullScreen,
        userIsCreator: userIsCreator,
        onTapReport: () => onTapReport?.call(),
      );
}
