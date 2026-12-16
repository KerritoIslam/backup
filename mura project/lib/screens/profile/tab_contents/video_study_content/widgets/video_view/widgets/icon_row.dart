import 'package:flutter/material.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:mura/widgets/icon_fill_stack.dart';

class VideoViewIconRow extends StatefulWidget {
  const VideoViewIconRow({
    super.key,
    required this.video,
    required this.profileUsersInfo,
    required this.userVotedHelpful,
    required this.helpfulCount,
    required this.userVotedUnHelpful,
    required this.unHelpfulCount,
    required this.userFaved,
    required this.favedCount,
    required this.userBcasted,
    required this.bcastedCount,
    required this.onTapHelpful,
    required this.onTapUnHelpful,
    required this.onTapFave,
    required this.onTapBcast,
    required this.onTapReport,
    this.fullScreenManagement = false,
    this.userIsCreator = false,
  });

  final Video video;
  final UserInfo? profileUsersInfo;
  final bool userVotedHelpful;
  final int helpfulCount;
  final bool userVotedUnHelpful;
  final int unHelpfulCount;
  final bool userFaved;
  final int favedCount;
  final bool userBcasted;
  final int bcastedCount;
  final VoidCallback onTapHelpful;
  final VoidCallback onTapUnHelpful;
  final VoidCallback onTapFave;
  final VoidCallback onTapBcast;
  final VoidCallback onTapReport;
  final bool fullScreenManagement;
  final bool userIsCreator;

  @override
  State<VideoViewIconRow> createState() => _VideoViewIconRowState();
}

class _VideoViewIconRowState extends State<VideoViewIconRow> {
  late int helpfulCount;
  late int unHelpfulCount;
  late int favedCount;
  late bool userBcasted;
  late int bcastedCount;
  late bool userVotedHelpful;
  late bool userVotedUnHelpful;
  late bool userFaved;

  @override
  void initState() {
    helpfulCount = widget.helpfulCount;
    unHelpfulCount = widget.unHelpfulCount;
    favedCount = widget.favedCount;
    userBcasted = widget.userBcasted;
    bcastedCount = widget.bcastedCount;
    userVotedHelpful = widget.userVotedHelpful;
    userVotedUnHelpful = widget.userVotedUnHelpful;
    userFaved = widget.userFaved;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double imageHeight = 31;
    double imageWidth = imageHeight + 38;
    double iconSize = imageHeight * 1.1;
    UserModel userModel = UserModel.of(context);
    bool currUserIsVideoAuthor = userModel.userId == widget.video.author;
    bool userReported = widget.video.reports!.contains(userModel.userId);
    return Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconFillStack(
                  fillLeft: 18.9,
                  fillRight: 18.9,
                  selectedWidget: _iconWithWords(
                      imageIcon: Image.asset(
                        Assets.helpful_selected,
                      ),
                      label: "",
                      onTap: () {
                        widget.onTapHelpful();
                        if (widget.fullScreenManagement) {
                          _onTapHelpful();
                        }
                      },
                      fillIcon: true,
                      showTextValue: false,
                      showNumValue: false,
                      height: imageHeight,
                      width: imageWidth),
                  unselectedWidget: _iconWithWords(
                      imageIcon: Opacity(
                        opacity: userVotedHelpful ? 1 : AppConstants.disabledOpacity,
                        child: Image.asset(
                          Assets.helpful_unselected,
                        ),
                      ),
                      label: AppLanguage.helpful,
                      onTap: () {
                        widget.onTapHelpful();
                        if (widget.fullScreenManagement) {
                          _onTapHelpful();
                        }
                      },
                      fillIcon: false,
                      showTextValue: false,
                      showNumValue:
                          userVotedHelpful || (helpfulCount != 0 && currUserIsVideoAuthor),
                      numValue: helpfulCount,
                      height: imageHeight,
                      width: imageWidth),
                  isSelected: userVotedHelpful),
              IconFillStack(
                  fillLeft: 18.7,
                  fillRight: 18.4,
                  selectedWidget: _iconWithWords(
                      imageIcon: Image.asset(
                        Assets.unhelpful_selected,
                      ),
                      label: "",
                      onTap: () {
                        widget.onTapUnHelpful();
                        if (widget.fullScreenManagement) {
                          _onTapUnHelpful();
                        }
                      },
                      fillIcon: true,
                      showTextValue: false,
                      showNumValue: false,
                      height: imageHeight,
                      width: imageWidth),
                  unselectedWidget: _iconWithWords(
                      imageIcon: Opacity(
                        opacity: userVotedUnHelpful ? 1 : AppConstants.disabledOpacity,
                        child: Image.asset(
                          Assets.unhelpful_unselected,
                        ),
                      ),
                      label: AppLanguage.unhelpful,
                      onTap: () {
                        widget.onTapUnHelpful();
                        if (widget.fullScreenManagement) {
                          _onTapUnHelpful();
                        }
                      },
                      fillIcon: false,
                      showTextValue: false,
                      showNumValue:
                          userVotedUnHelpful || (unHelpfulCount != 0 && currUserIsVideoAuthor),
                      numValue: unHelpfulCount,
                      height: imageHeight,
                      width: imageWidth),
                  isSelected: userVotedUnHelpful),
              IconFillStack(
                  fillLeft: 0,
                  fillTop: 1,
                  selectedWidget: _iconWithWords(
                      imageIcon: Icon(
                        Icons.bookmark,
                        size: iconSize - 9,
                        color: AppColors.spcardcolor,
                      ),
                      label: "",
                      onTap: () {
                        widget.onTapFave();
                        if (widget.fullScreenManagement) {
                          _onTapFave();
                        }
                        if (userFaved) {
                          AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
                        } else {
                          AppMethods.showToast(context,
                              message: AppLanguage.toastMessageOnFaveVideo);
                        }
                      },
                      fillIcon: true,
                      showTextValue: false,
                      showNumValue: false,
                      height: imageHeight,
                      width: imageWidth),
                  unselectedWidget: _iconWithWords(
                      imageIcon: Icon(
                        Icons.bookmark_outline,
                        size: iconSize,
                        color: AppColors.white,
                        shadows: userFaved
                            ? null
                            : [
                                Shadow(
                                    color: AppColors.black, blurRadius: 1.0, offset: Offset(1, 1))
                              ],
                      ),
                      label: AppLanguage.fave,
                      onTap: () {
                        widget.onTapFave();
                        if (widget.fullScreenManagement) {
                          _onTapFave();
                        }
                        if (userFaved) {
                          AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
                        } else {
                          AppMethods.showToast(context,
                              message: AppLanguage.toastMessageOnFaveVideo);
                        }
                      },
                      fillIcon: false,
                      showTextValue: userFaved || (favedCount != 0 && currUserIsVideoAuthor),
                      textValue: AppLanguage.unFave,
                      showNumValue: false,
                      height: imageHeight,
                      width: imageWidth),
                  isSelected: userFaved),
              IconFillStack(
                  fillTop: 2.8,
                  fillLeft: 0,
                  selectedWidget: _iconWithWords(
                      imageIcon: Transform.translate(
                        offset: Offset(0, -5),
                        child: Transform.scale(
                          scaleY: 1,
                          scaleX: 1.55,
                          child: Icon(
                            MdiIcons.bullhorn,
                            size: iconSize - 12,
                            color: AppColors.secondaryAccent,
                          ),
                        ),
                      ),
                    label: "",
                    onTap: () {
                      widget.onTapBcast();
                      if (widget.fullScreenManagement) {
                        _onTapBcast(context);
                      }
                    },
                    showTextValue: false,
                    showNumValue: false,
                      fillIcon: true,
                          height: imageHeight,
                          width: imageWidth
                  ),
                  unselectedWidget: _iconWithWords(
                      imageIcon: Transform.translate(
                        offset: Offset(0, -5),
                        child: Icon(
                          MdiIcons.bullhornOutline,
                          size: iconSize + 3,
                          color: AppColors.white,
                          shadows: userBcasted
                              ? null
                              : [
                                  Shadow(
                                      color: AppColors.black, blurRadius: 1.0, offset: Offset(1, 1))
                                ],
                        ),
                      ),
                      label: AppLanguage.bcast,
                      onTap: () {
                        widget.onTapBcast();
                        if (widget.fullScreenManagement) {
                          _onTapBcast(context);
                        }
                      },
                      showTextValue: userBcasted || (bcastedCount != 0 && currUserIsVideoAuthor),
                      textValue: AppLanguage.bcasted,
                      showNumValue: false,
                      fillIcon: false,
                      height: imageHeight,
                      width: imageWidth),
                  isSelected: userBcasted),
              if (!widget.userIsCreator) ...[
                IconFillStack(
                    fillLeft: 0.5,
                    fillTop: 0.5,
                    selectedWidget: _iconWithWords(
                        imageIcon: Transform.scale(
                          scaleX: 3.2,
                          scaleY: 2.5,
                          child: Icon(
                            Icons.flag,
                            size: iconSize - 25,
                            color: AppColors.redAccent,
                          ),
                        ),
                        label: "",
                        onTap: widget.onTapReport,
                        showTextValue: false,
                        showNumValue: false,
                        fillIcon: true,
                        height: imageHeight,
                        width: imageWidth
                    ),
                    unselectedWidget: _iconWithWords(
                        imageIcon: Icon(
                          Icons.flag_outlined,
                          size: iconSize,
                          color: Colors.white,
                          shadows: userReported
                              ? null
                              : [
                                  Shadow(
                                      color: AppColors.black, blurRadius: 1.0, offset: Offset(1, 1))
                                ],
                        ),
                        label: AppLanguage.report,
                        onTap: widget.onTapReport,
                        showTextValue: userReported,
                        textValue: AppLanguage.reported,
                        showNumValue: false,
                        fillIcon: false,
                        height: imageHeight,
                        width: imageWidth),
                    isSelected: userReported),
          ]
        ]));
  }

  Widget _iconWithWords(
      {Widget? imageIcon,
      required String label,
      required VoidCallback onTap,
      required bool showNumValue,
      required bool showTextValue,
      required bool fillIcon,
      int? numValue,
      String? textValue,
      required double height,
      double? width}) {
    return TappableContainer(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
          SizedBox(
            height: height,
            width: width,
            child: imageIcon, 
          ),
          SizedBox(
            height: 5,
          ),
          TextDisplay(
            fontSize: FontSize.small,
            text: showNumValue && numValue != null
                ? numValue.thousandsWithCommas
                : showTextValue && textValue != null
                    ? textValue
                    : label,
            textAlign: TextAlign.center,
          )
        ]));
  }

  void _onTapHelpful() => setState(() {
      if (userVotedHelpful) {
        helpfulCount--;
      } else {
        if (userVotedUnHelpful) {
          userVotedUnHelpful = !userVotedUnHelpful;
          unHelpfulCount--;
        }
        helpfulCount++;
      }
      userVotedHelpful = !userVotedHelpful;
    });

  void _onTapUnHelpful() => setState(() {
      if (userVotedUnHelpful) {
        unHelpfulCount--;
      } else {
        if (userVotedHelpful) {
          userVotedHelpful = !userVotedHelpful;
          helpfulCount--;
        }
        unHelpfulCount++;
      }
      userVotedUnHelpful = !userVotedUnHelpful;
    });

  void _onTapFave() => setState(() {
      if (userFaved) {
        favedCount--;
      } else {
        favedCount++;
      }
      userFaved = !userFaved;
    });

  void _onTapBcast(BuildContext context) => bcastDialog(context,
        title: widget.video.title,
        type: BcastType.video,
        typeId: widget.video.id!,
        studyVideoAuthorId: widget.video.author,
        onTap: (message) => setState(() {
            if (!userBcasted) {
              userBcasted = !userBcasted;
            }
            bcastedCount++;
          }));
}
