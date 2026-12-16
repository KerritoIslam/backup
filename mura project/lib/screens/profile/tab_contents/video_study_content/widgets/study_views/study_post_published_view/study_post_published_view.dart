import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/study_cite.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/recent_read_view.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/main_input_section.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_published_view/widgets/bottom_section/bottom_section.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_published_view/widgets/header_section.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_published_view/widgets/title_details_helpful_section.dart';
import 'package:mura/widgets/dialogs/bcast_dialog.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/bottom_row_buttons.dart';

import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_avatar.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/space.dart' as space;
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_area_of_expertise.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_author_name.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_top_row/widgets/post_cert_ver_icon.dart';

import '../../../../../../../extensions/date_time.dart';
import 'package:mura/widgets/dialogs/report_dialog.dart';
import 'package:mura/objects/chat_message.dart';

class StudyPostPublishedView extends StatefulWidget {
  const StudyPostPublishedView({
    super.key,
    this.post,
    this.belongsToUser = false,
    required this.currentUserInfo,
    required this.isProgram,
  });
  final StudyPost? post;
  final bool belongsToUser;
  final UserInfo? currentUserInfo;
  final bool isProgram;

  @override
  State<StudyPostPublishedView> createState() => _StudyPostPublishedViewState();
}

class _StudyPostPublishedViewState extends State<StudyPostPublishedView> {
  late StudyPost _post;
  late Timer _timer;
  late UserModel userModel;
  late Database database;
  late Future _citedStudyUserInfos;
  bool isBackSelected = false;
  Future? _originalPosterUserInfoFuture;
  final ScrollController _controller = ScrollController();
  bool _isStuck = false;
  final GlobalKey _key = GlobalKey();

  @override
  void initState() {
    userModel = UserModel.of(context, listen: false);
    database = Database(userId: userModel.userId);
    _post = widget.post ??
        StudyPost(
            id: "${DateTime.now().forID}${widget.currentUserInfo!.userId}",
            title: "");
    _originalPosterUserInfoFuture =
        database.downloadUserInfo(userId: widget.post!.author);
    _readTimer();
    _refreshCitedStudyUserInfos();
    WidgetsBinding.instance.addPostFrameCallback(_afterLayout);
    super.initState();
  }

  @override
  void dispose() {
    if (!widget.belongsToUser && _timer.isActive) {
      _timer.cancel();
    }
    super.dispose();
  }

  void _afterLayout(_) {
    _controller.addListener(
      () {
        final RenderBox renderBox =
            _key.currentContext?.findRenderObject() as RenderBox;

        final Offset offset = renderBox.localToGlobal(Offset.zero);
        final double startY = offset.dy;

        setState(() {
          _isStuck = startY <= 830;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
        showAppBar: false,
        hasAppBar: false,
        child: Stack(children: [
          SingleChildScrollView(
            controller: _controller,
            child: FutureBuilder(
                future: _citedStudyUserInfos,
                builder: (context, snapshot) {
                  List<UserInfo> citedStudyAuthorsUserInfos = [];
                  if (snapshot.hasData) {
                    Map<String, Map<String, dynamic>> snapshotMap =
                        snapshot.data as Map<String, Map<String, dynamic>>;
                    for (MapEntry entry in snapshotMap.entries) {
                      UserInfo info = UserInfo.fromMap(entry.value);
                      info.userId = entry.key;
                      citedStudyAuthorsUserInfos.add(info);
                    }
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StudyPublishedViewHeaderSection(post: _post),
                      sp.Space(),
                      StudyPublishedViewTitleDetailsHelpfulSection(
                        post: _post,
                        onTapHelpful: _onTapHelpful,
                        onTapUnHelpful: _onTapUnHelpful,
                      ),
                      sp.Space(),
                      Stack(
                        children: [
                          StudyEditViewMainInputSection(
                              post: _post,
                              isPublished: true,
                              faveIconOnTap: _onTapFave,
                              bcastIconOnTap: _onTapBcast,
                              reportIconOnTap: _onTapReport,
                              curUserId: userModel.userId,
                              isBackSelected: isBackSelected,
                              onChangeStudy: (StudyPost? study) {
                                database.updateStudyPost(
                                    studyUserId: _post.author,
                                    update: _post.toMap());
                              },
                              onSecondaryTabChange: (Map x) {},
                              citedStudyAuthorsUserInfos:
                                  citedStudyAuthorsUserInfos),
                          Positioned(
                            bottom: 0,
                            child: Visibility(
                              visible: _isStuck,
                              child: StudyViewMainInputSectionBottomRowIcons(
                                post: _post,
                                isPublished: true,
                                faveIconOnTap: _onTapFave,
                                bcastIconOnTap: _onTapBcast,
                                reportIconOnTap: _onTapReport,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 70,
                        child: FutureBuilder(
                            future: _originalPosterUserInfoFuture,
                            builder:
                                (BuildContext context, AsyncSnapshot snapshot) {
                              if (!snapshot.hasData) {
                                return LoadingIndicator();
                              } else {
                                Map<String, dynamic> originalPosterMap =
                                    snapshot.data!.data() as Map<String, dynamic>;
                                final UserInfo userInfo =
                                    UserInfo.fromMap(originalPosterMap);
                                return Padding(
                                  padding: EdgeInsets.all(Dimensions.SLIM_NORMAL_MARGIN),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        VillageAvatar(
                                            sourceUrl: userInfo.avatar,
                                            userId: widget.post!.author,
                                            size: 45),
                                        space.Space(
                                          spacing: space.Spacing.small,
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(children: [
                                              PostAuthorName(userInfo: userInfo),
                                              if (userInfo.isVerified) ...[
                                                PostCertVerIcon(userInfo: userInfo)
                                              ]
                                            ]),
                                            PostAreaOfExpertise(
                                              userInfo: userInfo,
                                            ),
                                          ],
                                        ),
                                      ]),
                                );
                              }
                            }),
                      ),
                      StudyPublishedViewBottomSection(
                        key: _key,
                        post: _post,
                        currentUserInfo: widget.currentUserInfo,
                        citedStudyAuthorsUserInfos: citedStudyAuthorsUserInfos,
                        isProgram: widget.isProgram,
                      )
                    ],
                  );
                }),
          ),
          Positioned(
            top: 2,
            left: 2,
            child: SafeArea(
              child: TappableIcon(
                Icons.arrow_back_rounded,
                size: kToolbarHeight * 0.65,
                color: AppColors.appbarIcons,
                onTap: () {
                  setState(() {
                    isBackSelected = true;
                  });
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
          if (!_isStuck)
            Positioned(
              bottom: 0,
              child: StudyViewMainInputSectionBottomRowIcons(
                post: _post,
                isPublished: true,
                faveIconOnTap: _onTapFave,
                bcastIconOnTap: _onTapBcast,
                reportIconOnTap: _onTapReport,
              ),
            )
        ]));
  }

  void _onTapHelpful() {
    setState(() {
      if (_post.helpfulVotes!.contains(userModel.userId)) {
        _post.helpfulVotes!.remove(userModel.userId);
      } else {
        _post.helpfulVotes!.add(userModel.userId);
        if (_post.unHelpfulVotes!.contains(userModel.userId)) {
          _post.unHelpfulVotes!.remove(userModel.userId);
        }
      }
    });
    _updateStudy();
  }

  void _onTapUnHelpful() {
    setState(() {
      if (_post.unHelpfulVotes!.contains(userModel.userId)) {
        _post.unHelpfulVotes!.remove(userModel.userId);
      } else {
        _post.unHelpfulVotes!.add(userModel.userId);
        if (_post.helpfulVotes!.contains(userModel.userId)) {
          _post.helpfulVotes!.remove(userModel.userId);
        }
      }
    });
    _updateStudy();
  }

  void _onTapFave() {
    if (_post.faves!.contains(userModel.userId)) {
      database.removeUserFave(faveIdToRemove: _post.id!);
      _post.faves!.remove(userModel.userId);
    } else {
      database.addUserFave(
          faveAsMap: Fave(
                  type: FaveType.study,
                  id: _post.id!,
                  faveDate: TimeStamp.now(),
                  videoStudyAuthor: _post.author)
              .toMap());
      _post.faves!.add(userModel.userId);
    }
    _updateStudy();
    if (_post.faves!.contains(userModel.userId)) {
      AppMethods.showToast(context,
          message: AppLanguage.toastMessageOnFaveStudy);
    } else {
      AppMethods.showToast(context, message: AppLanguage.toastMessageOnUnFaved);
    }
  }

  void _onTapBcast() {
    bcastDialog(context,
        title: _post.title,
        type: BcastType.study,
        typeId: _post.id!,
        studyVideoAuthorId: _post.author, onTap: (message) {
      if (!_post.bcasts!.contains(userModel.userId)) {
        _post.bcasts!.add(userModel.userId);
        _updateStudy();
        AppMethods.showToast(context,
            message: AppLanguage.toastMessageOnBcastStudy);
      }
    });
  }

  void _onTapReport() {
    if (_post.reports!.contains(userModel.userId)) {
      AppMethods.showToast(context,
          message: AppLanguage.toastMessageOnAlreadyReported);
    } else {
      launchReportDialog(context,
          itemId: _post.id!,
          reportSourceType: ReportSourceType.study, onDone: () {
        _post.reports!.add(userModel.userId);
        database.updateStudyPost(
            studyUserId: _post.author, update: _post.toMap());
      });
    }
  }

  void _updateStudy() =>
      database.updateStudyPost(studyUserId: _post.author, update: _post.toMap());

  void _readTimer() {
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      if (!widget.belongsToUser) {
        _post.views++;
        database.updateStudyPost(
            studyUserId: _post.author, update: _post.toMap());
      }
      _timer.cancel();
      _addStudyToUserRecentViews();
    });
  }

  /// In order to show study author names we will need to download author userInfos
  void _refreshCitedStudyUserInfos() {
    Database database = Database(userId: "");
    List<StudyCite> allCites = widget.post!.mainTabContentCites! +
        widget.post!.secondaryTabParagraphCites!;
    Set<String> citedStudyAuthors =
        allCites.map((cite) => cite.studyAuthor).toSet();
    _citedStudyUserInfos =
        database.downloadListOfUserInfos(userIds: citedStudyAuthors.toList());
  }

  _addStudyToUserRecentViews() async {
    // Add study to user's recently viewed
    if (widget.currentUserInfo != null) {
      late RecentReadView view;
      UserInfo info = widget.currentUserInfo!;
      database
          .downloadUserRecentlyViewedStudys(viewUserId: info.userId)
          .then((snapshot) {
        final documentList = (snapshot as QuerySnapshot).docs;
        List<RecentReadView> userViews = [];
        for (var element in documentList) {
          final elementData = (element.data() ?? {}) as Map<String, dynamic>;
          userViews.add(RecentReadView.fromMap(elementData));
        }
        int index = userViews.indexWhere((view) => view.id == _post.id);
        if (index != -1) {
          userViews[index].datetime = TimeStamp.now();
          database.updateUserRecentlyViewedStudy(
              viewUserId: info.userId, view: userViews[index].toMap());
        } else {
          view = RecentReadView(datetime: TimeStamp.now(), id: _post.id!);
          database.uploadUserRecentlyViewedStudy(
              viewUserId: info.userId, view: view.toMap());
        }
      });
    }
  }
}