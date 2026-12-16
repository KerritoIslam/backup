import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/widgets/main_input_section/widgets/main_tabs.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class SliverTabBar extends StatefulWidget { 
  const SliverTabBar({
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
    required this.onTabChange,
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
  final ValueSetter<int> onTabChange;
  @override
  State<SliverTabBar> createState() => _BlogEditViewMainInputSectionState();
}

class _BlogEditViewMainInputSectionState extends State<SliverTabBar> with TickerProviderStateMixin {
  int initialIndex = 0;
  final ScrollController _scrollController = ScrollController();
  late final optionMap;
//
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
      StudyPostSecondaryTabType.checklist: widget.post.secondaryTabChecklistEntries?[0][1].isNotEmpty,
    };

    super.initState();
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




    return Padding(
      padding: const EdgeInsets.only(top: 30.0),
      child: StudyEditViewMainTabs(
        showExpel: _showExpel,
        post: widget.post,
        onTapExpel: (StudyPostSecondaryTabType tab) {
          setState(() {
            if (widget.tabController.index > 0) {
              widget.onTabChange.call(1);
            }
            initialIndex = widget.tabController.index;
            optionMap[tab] = false;
            _showExpel = null;
            widget.onSecondaryTabChange(optionMap);
            _clearTab(tab, widget.post);
          });
        },
        selectedOptions: selectedOptions,
        isPublished: widget.isPublished,
        controller: widget.tabController,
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
              if (widget.tabController.index > 0) {
                widget.onTabChange.call(1);
              }
              initialIndex = widget.tabController.index;
              optionMap[tab] = false;
              widget.onSecondaryTabChange(optionMap);
              _clearTab(tab, widget.post);
            });
          }, rightButtonColor: AppColors.stopAccent, rightButtonMessage: AppLanguage.cancel, onRightClick: () {});
        },
        onTap: (int index) {
          if (index >= 0 && index < widget.tabController.length) {
            setState(() {
              final updatedIndex = index == widget.tabController.length - 1 && !widget.isPublished
                  ? widget.tabController.previousIndex
                  : index;
              widget.onTabChange.call(updatedIndex);
              initialIndex = widget.tabController.index;
            });
          }
        },
        onChangeStudy: widget.onChangeStudy,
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
