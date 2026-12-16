import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/bottom_row_buttons.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/paragraph_input_section/paragraph_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/secondary_tab_input/secondary_input_section.dart';

class SliverTabBarView extends StatefulWidget {
  const SliverTabBarView({
    super.key,
    required this.post,
    required this.onChangeStudy,
    required this.onSecondaryTabChange,
    required this.isBackSelected,
    this.isPublished = false,
    this.faveIconOnTap,
    this.bcastIconOnTap,
    this.reportIconOnTap,
    this.allUserStudys,
    this.userFavedStudys,
    this.citedStudyAuthorsUserInfos,
    required this.curUserId,
    required this.tabController,
    this.widget,
  });

  final StudyPost post;
  final Function(StudyPost) onChangeStudy;
  final bool isBackSelected;
  final Function(Map) onSecondaryTabChange;
  final bool isPublished;
  final VoidCallback? faveIconOnTap;
  final VoidCallback? bcastIconOnTap;
  final VoidCallback? reportIconOnTap;
  final List<StudyPost>? allUserStudys;
  final List<StudyPost>? userFavedStudys;
  final List<UserInfo>? citedStudyAuthorsUserInfos;
  final String curUserId;
  final TabController tabController;
  final Widget? widget;
  @override
  State<SliverTabBarView> createState() => _SliverTabBarViewState();
}

class _SliverTabBarViewState extends State<SliverTabBarView> with TickerProviderStateMixin {
  int initialIndex = 0;
  // final ScrollController _scrollController = ScrollController();
  late final optionMap;

  final iconMap = {
    StudyPostSecondaryTabType.paragraph: CupertinoIcons.paragraph,
    StudyPostSecondaryTabType.list: Icons.list,
    StudyPostSecondaryTabType.table: Icons.table_chart_sharp,
    StudyPostSecondaryTabType.checklist: Icons.check_box
  };

  // BlogPostSecondaryTabType? _showExpel;

  @override
  void initState() {
    optionMap = {
      StudyPostSecondaryTabType.paragraph: widget.post.secondaryTabParagraphContent != "",
      StudyPostSecondaryTabType.list: widget.post.secondaryTabListEntries?.isNotEmpty,
      StudyPostSecondaryTabType.table: widget.post.secondaryTabTableEntries?[0][0].isNotEmpty,
      StudyPostSecondaryTabType.checklist: widget.post.secondaryTabChecklistEntries?[0][1].isNotEmpty,
    };

    super.initState();
  }

  @override
  void dispose() {
    // _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // List<BlogPostSecondaryTabType> unselectedOptions = [];
    // print('hello ${_controller.index}');

    List<StudyPostSecondaryTabType> selectedOptions = [];
    List<StudyPostSecondaryTabType> unselectedOptions = [];

    optionMap.forEach((key, value) {
      if (value) {
        selectedOptions.add(key);
      } else {
        unselectedOptions.add(key);
      }
    });

    List<Widget> tabBarViews = [
      StudyEditViewParagraphInput(
        post: widget.post,
        isPublished: widget.isPublished,
        isPrimaryTab: true,
        onChangeStudy: widget.onChangeStudy,
        allUserStudys: widget.allUserStudys,
        userFavedStudys: widget.userFavedStudys,
        citedStudyAuthorsUserInfos: widget.citedStudyAuthorsUserInfos,
      ),
      for (StudyPostSecondaryTabType option in selectedOptions) ...[
        StudyEditViewSecondaryTabInputSection(
            post: widget.post,
            tabType: option,
            isBackSelected: widget.isBackSelected,
            onChangeStudy: widget.onChangeStudy,
            isPublished: widget.isPublished,
            allUserStudys: widget.allUserStudys ?? [],
            userFavedStudys: widget.userFavedStudys ?? [],
            citedStudyAuthorsUserInfos: widget.citedStudyAuthorsUserInfos ?? [],
            userId: widget.curUserId)
      ],
      Placeholder(),
    ];

    return Stack(
      children: [
        Container(
          constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height * .74),
          decoration: BoxDecoration(color: AppColors.white),
          child: widget.widget ?? tabBarViews[widget.tabController.index],
        ),
        Positioned(
          bottom: 0,
          child: StudyViewMainInputSectionBottomRowIcons(
            post: widget.post,
            isPublished: widget.isPublished,
            faveIconOnTap: widget.faveIconOnTap,
            bcastIconOnTap: widget.bcastIconOnTap,
            reportIconOnTap: widget.reportIconOnTap,
          ),
        ),
      ],
    );
  }
}
