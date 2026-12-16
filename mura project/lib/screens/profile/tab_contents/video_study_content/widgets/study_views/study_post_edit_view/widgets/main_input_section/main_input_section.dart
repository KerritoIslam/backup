import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/bottom_row_buttons.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/main_tabs.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/paragraph_input_section/paragraph_input.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/secondary_tab_input/secondary_input_section.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:flutter/cupertino.dart';

class StudyEditViewMainInputSection extends StatefulWidget {
  const StudyEditViewMainInputSection({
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

  @override
  State<StudyEditViewMainInputSection> createState() => _StudyEditViewMainInputSectionState();
}

class _StudyEditViewMainInputSectionState extends State<StudyEditViewMainInputSection>
    with TickerProviderStateMixin {
  TabController? _controller;
  int initialIndex = 0;
  late final ScrollController _scrollController;
  late final Map<StudyPostSecondaryTabType, dynamic> optionMap;

  final iconMap = {
    StudyPostSecondaryTabType.paragraph: CupertinoIcons.paragraph,
    StudyPostSecondaryTabType.list: Icons.list,
    StudyPostSecondaryTabType.table: Icons.table_chart_sharp,
    StudyPostSecondaryTabType.checklist: Icons.check_box
  };

  StudyPostSecondaryTabType? _showExpel;

  @override
  void initState() {
    optionMap = {
      StudyPostSecondaryTabType.paragraph: widget.post.secondaryTabParagraphContent != "",
      StudyPostSecondaryTabType.list: widget.post.secondaryTabListEntries?[0][1].isNotEmpty,
      StudyPostSecondaryTabType.table: widget.post.secondaryTabTableEntries?[0][0].isNotEmpty,
      StudyPostSecondaryTabType.checklist:
          widget.post.secondaryTabChecklistEntries?[0][1].isNotEmpty,
    };
    _scrollController = ScrollController();
    super.initState();
  }

  @override
  void dispose() {  
    _scrollController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<StudyPostSecondaryTabType> unselectedOptions = [];

    List<StudyPostSecondaryTabType> selectedOptions = [];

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
            userId: widget.curUserId,
            tabType: option,
            isBackSelected: widget.isBackSelected,
            onChangeStudy: widget.onChangeStudy,
            isPublished: widget.isPublished,
            allUserStudys: widget.allUserStudys ?? [],
            userFavedStudys: widget.userFavedStudys ?? [],
            citedStudyAuthorsUserInfos: widget.citedStudyAuthorsUserInfos ?? [])
      ],
      Placeholder(),
    ];
    _controller?.dispose();
    _controller =
        TabController(length: 2 + selectedOptions.length, vsync: this, initialIndex: initialIndex);

    return GestureDetector(
      onTap: () {
        setState(() {
          _showExpel = null;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
              width: double.infinity,
              height: Dimensions.TABBAR_HEIGHT,
              child: StudyEditViewMainTabs(
                showExpel: _showExpel,
                post: widget.post,
                onTapExpel: (StudyPostSecondaryTabType tab) {
                  setState(() {
                    if (_controller != null && _controller!.index > 0) {
                      _controller?.index -= 1;
                    }
                    initialIndex = _controller?.index ?? 0;
                    optionMap[tab] = false;
                    _showExpel = null;
                    widget.onSecondaryTabChange(optionMap);
                    _clearTab(tab, widget.post);
                  });
                },
                selectedOptions: selectedOptions,
                isPublished: widget.isPublished,
                controller: _controller,
                onShowExpel: (StudyPostSecondaryTabType tab) => setState(() {
                  _showExpel = tab;
                  Future.delayed(AppConstants.reverseAction).then((_) {
                    setState(() {
                      _showExpel = null;
                    });
                  });
                }),
                onDelete: (StudyPostSecondaryTabType tab) {
                  AppDialog.twoButtonDialog(context,
                      message: AppLanguage.deletetTabConfirmation,
                      leftButtonColor: AppColors.mainAccent,
                      leftButtonMessage: AppLanguage.delete, onLeftClick: () {
                    setState(() {
                      if (_controller != null && _controller!.index > 0) {
                        _controller?.index -= 1;
                      }
                      initialIndex = _controller?.index ?? 0;
                      optionMap[tab] = false;
                      widget.onSecondaryTabChange(optionMap);
                      _clearTab(tab, widget.post);
                    });
                  },
                      rightButtonColor: AppColors.stopAccent,
                      rightButtonMessage: AppLanguage.cancel,
                      onRightClick: () {});
                },
                onTap: (int index) {
                  if (_controller != null && index == _controller!.length - 1) {
                    AppDialog.optionsDialog(context,
                        height: MediaQuery.of(context).size.height * .179,
                        content: ListView.builder(
                          controller: _scrollController,
                          shrinkWrap: true,
                          itemCount: unselectedOptions.length,
                          itemBuilder: (context, index) {
                            return TappableContainer(
                              height: MediaQuery.of(context).size.height * .045,
                              padding: EdgeInsets.symmetric(vertical: Dimensions.SLIM_MARGIN),
                              decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(width: 1, color: AppColors.feintDark)),
                              ),
                              child: Row(
                                children: [
                                  Icon(iconMap[unselectedOptions[index]],
                                      color: AppColors.feintDark.withOpacity(1)),
                                  sp.Space(spacing: sp.Spacing.small),
                                  TextDisplay(text: unselectedOptions[index].name.title()),
                                ],
                              ),
                              onTap: () {
                                setState(() {
                                  optionMap[unselectedOptions[index]] = true;
                                  widget.onSecondaryTabChange(optionMap);
                                });
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ));
                  }
                  if (_controller != null) {
                    setState(() {
                      _controller?.index = index == _controller!.length - 1 && !widget.isPublished
                          ? _controller!.previousIndex
                          : index;
                      initialIndex = _controller?.index ?? 0;
                    });
                  }
                },
                onChangeStudy: widget.onChangeStudy,
              )),
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              Container(
                  constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height * .74),
                  decoration: BoxDecoration(color: AppColors.white),
                  child: tabBarViews[_controller?.index ?? 0]),
              StudyViewMainInputSectionBottomRowIcons(
                post: widget.post,
                isPublished: widget.isPublished,
                faveIconOnTap: widget.faveIconOnTap,
                bcastIconOnTap: widget.bcastIconOnTap,
                reportIconOnTap: widget.reportIconOnTap,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _clearTab(StudyPostSecondaryTabType tab, StudyPost post) {
    setState(() {
      switch (tab) {
        case StudyPostSecondaryTabType.paragraph:
          post.secondaryTabParagraphContent = "";
          post.secondaryTabParagraphName = "";
          post.secondaryTabParagraphCites = [];
          break;
        case StudyPostSecondaryTabType.table:
          post.secondaryTabTableName = "";
          post.secondaryTabTableEntries = [];
          break;
        case StudyPostSecondaryTabType.list:
          post.secondaryTabListName = "";
          post.secondaryTabListEntries = [];
          break;
        case StudyPostSecondaryTabType.checklist:
          post.secondaryTabChecklistName = "";
          post.secondaryTabChecklistEntries = [];
          break;
      }
    });
  }
}
