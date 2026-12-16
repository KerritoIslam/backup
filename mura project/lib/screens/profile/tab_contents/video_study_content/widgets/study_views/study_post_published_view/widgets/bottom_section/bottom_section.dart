import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/study_cite.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/recommended_study/recommended_study_list.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_published_view/widgets/bottom_section/bottom_section_tabs.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/village_card_response_list.dart';
import 'package:mura/widgets/loading_indicator.dart';

class StudyPublishedViewBottomSection extends StatefulWidget {
  const StudyPublishedViewBottomSection({
    super.key,
    required this.post,
    required this.currentUserInfo,
    required this.citedStudyAuthorsUserInfos,
    required this.isProgram,
  });

  final StudyPost post;
  final UserInfo? currentUserInfo;
  final List<UserInfo> citedStudyAuthorsUserInfos;
  final bool isProgram;

  @override
  State<StudyPublishedViewBottomSection> createState() => _StudyPublishedViewBottomSectionState();
}

class _StudyPublishedViewBottomSectionState extends State<StudyPublishedViewBottomSection>
    with TickerProviderStateMixin {
  late TabController _controller;
  late Future _recommendedStudys;
  late Future _referencedStudys;
  final ValueNotifier<bool> isEditPost = ValueNotifier(false);
  final FocusNode focusNode = FocusNode();

  @override
  void initState() {
    int numTabs = 3;
    if (widget.post.recommendedStudys!.isEmpty) {
      numTabs--;
    }
    if (!widget.post.hasReferences) {
      numTabs--;
    }
    _controller = TabController(length: numTabs, vsync: this);
    _controller.addListener(() {
      if (_controller.indexIsChanging) {
        setState(() {});
      }
    });
    Database database = Database(userId: "");
    _recommendedStudys =
        database.downloadListOfStudys(studyIds: {widget.post.author: widget.post.recommendedStudys!});
    Map<String, List<String>> referencesMap = {};
    List<StudyCite> allCitedStudys =
        widget.post.mainTabContentCites! + widget.post.secondaryTabParagraphCites!;
    for (StudyCite cite in allCitedStudys) {
      if (referencesMap.keys.contains(cite.studyAuthor)) {
        referencesMap[cite.studyAuthor]!.add(cite.studyId);
      } else {
        referencesMap[cite.studyAuthor] = [cite.studyId];
      }
    }
    _referencedStudys = database.downloadListOfStudys(studyIds: referencesMap);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
      child: Column(
        children: [
          Visibility(
              visible:
                  ((_showRecommendedTabView || _showReferencedTabView) && _showReferencedTabView)
                     ,
              child:
                  StudyPublishedViewBottomSectionTabs(post: widget.post, controller: _controller)),
          if (_showRecommendedTabView) _recommendedReferencedStudys(isRecommended: true),
          if (_showReferencedTabView) _recommendedReferencedStudys(isRecommended: false),
          if (_showResponsesTabView)
            VillageCardResponseListWrapper(
              type: VillageReplyType.study,
              parentPostAuthor: widget.post.author,
              parentPostId: widget.post.id!,
              userInfo: widget.currentUserInfo!,
              onUploadResponse: () {},
              isEditPost: isEditPost,
              focusNode: focusNode,
              onDelete: () {},
            )
        ],
      ),
    );
  }

  bool get _showRecommendedTabView => (_controller.index == 0 && _hasRecommends);

  bool get _showReferencedTabView =>
      _hasReferences &&
      ((_controller.index == 0 && !_hasRecommends) || (_controller.index == 1 && _hasRecommends));

  bool get _showResponsesTabView =>
      _controller.index == 2 ||
      (_controller.index == 0 && !_hasRecommends && !_hasReferences) ||
      (_controller.index == 1 &&
          ((_hasRecommends && !_hasReferences) || (!_hasRecommends && _hasReferences)));

  bool get _hasRecommends => widget.post.recommendedStudys!.isNotEmpty;
  bool get _hasReferences => widget.post.hasReferences;

  Widget _recommendedReferencedStudys({required bool isRecommended}) {
    return SizedBox(
        height: MediaQuery.of(context).size.height * .16,
        child: FutureBuilder(
            future: isRecommended ? _recommendedStudys : _referencedStudys,
            builder: (context, AsyncSnapshot snapshot) {
              List<StudyPost> recRefStudys = [];
              if (snapshot.hasData) {
                (snapshot.data as Map).forEach((key, value) {
                  StudyPost currPost = StudyPost.fromMap(value);
                  currPost.id = key;
                  recRefStudys.add(currPost);
                });
                return StudyEditViewRecommendedReferencedStudysList(
                  post: widget.post,
                  onStudyTap: (StudyPost studyId) {}, // No action in published view
                  recommendedReferencedStudys: recRefStudys,
                  isPublished: true,
                  currentUserInfo: widget.currentUserInfo,
                  citedStudyAuthorsUserInfos: widget.citedStudyAuthorsUserInfos,
                  isRecommended: isRecommended,
                  isProgram: widget.isProgram,
                );
              } else {
                return LoadingIndicator();
              }
            }));
  }
}
