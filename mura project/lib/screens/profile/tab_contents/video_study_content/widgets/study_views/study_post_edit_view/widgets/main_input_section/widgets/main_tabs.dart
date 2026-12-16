import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/tappables/tappable_icon.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

extension StringExtension on String {
  String title() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}

class StudyEditViewMainTabs extends StatefulWidget {
  const StudyEditViewMainTabs({
    super.key,
    required this.post,
    required this.controller,
    required this.onChangeStudy,
    required this.onTap,
    required this.onDelete,
    required this.onShowExpel,
    required this.selectedOptions,
    required this.onTapExpel,
    required this.isPublished,
    required this.showExpel,
  });

  final StudyPost post;
  final TabController? controller;
  final Function(StudyPost) onChangeStudy;
  final void Function(int) onTap;
  final void Function(StudyPostSecondaryTabType) onDelete;
  final void Function(StudyPostSecondaryTabType) onShowExpel;
  final void Function(StudyPostSecondaryTabType tab) onTapExpel;
  final List<StudyPostSecondaryTabType> selectedOptions;
  final bool isPublished;
  final StudyPostSecondaryTabType? showExpel;

  @override
  State<StudyEditViewMainTabs> createState() => _StudyEditViewMainTabsState();
}

class _StudyEditViewMainTabsState extends State<StudyEditViewMainTabs> {
  final TextEditingController tabTextController = TextEditingController();

  final Map hintTextMap = {
    StudyPostSecondaryTabType.paragraph: AppLanguage.paragraph,
    StudyPostSecondaryTabType.list: AppLanguage.list,
    StudyPostSecondaryTabType.table: AppLanguage.table,
    StudyPostSecondaryTabType.checklist: AppLanguage.checklist
  };

  @override
  Widget build(BuildContext context) {
    final Map tabTitleMap = {
      StudyPostSecondaryTabType.paragraph: widget.post.secondaryTabParagraphName,
      StudyPostSecondaryTabType.list: widget.post.secondaryTabListName,
      StudyPostSecondaryTabType.table: widget.post.secondaryTabTableName,
      StudyPostSecondaryTabType.checklist: widget.post.secondaryTabChecklistName,
    };

    final tabs = [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Tab(
              child: _tabInput(context,
                  hintText: AppLanguage.recipe,
                  tabTitle: widget.post.mainTabName,
                  index: 0, onChange: (String value) {
            widget.post.mainTabName = value;
            widget.onChangeStudy(widget.post);
          })),
        ),
        for (var i = 0; i < widget.selectedOptions.length; i++) ...[
          Container(
            height: double.infinity,
            color: widget.selectedOptions[i] == widget.showExpel
                ? AppColors.red
                : AppColors.transparent,
            child: studyTab(widget.selectedOptions[i], tabTitleMap[widget.selectedOptions[i]], i + 1,
                widget.showExpel),
          ),
        ],
        if(!widget.isPublished) ...[
          Icon(
            Icons.add,
            size: MediaQuery.of(context).size.height * .04,
            color: AppColors.white,
          ),
        ]
      ];

    return TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelPadding: EdgeInsets.zero,
      controller: widget.controller,
      indicator: BoxDecoration(
        color: AppColors.white,
      ),
      labelColor: FontColor.primary.color,
      labelStyle: TextStyle(
        fontSize: FontSize.normal.fontSize,
        fontWeight: FontWeight.bold,
      ),
      tabs: tabs,
      onTap: (index) {
        setState(() {});
        widget.onTap(index);
      },
    );
  }

  Widget _tabInput(
    BuildContext context, {
    required String hintText,
    required int index,
    required String tabTitle,
    required Function(String) onChange,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * .35,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .5),
      child: widget.controller?.index == index && !widget.isPublished
          ? TextFormField(
              initialValue: tabTitle,
              style: TextStyle(fontSize: FontSize.large.fontSize),
              inputFormatters: [
                LengthLimitingTextInputFormatter(15),
              ],
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.center,
              decoration: InputDecoration.collapsed(
                hintText: hintText,
                border: InputBorder.none,
              ),
              onFieldSubmitted: (value) {
                setState(() {
                  onChange(value);
                });
              },
              onSaved: (value) {
                setState(() {
                  onChange(value ?? "");
                });
              },
            )
          : TextDisplay(
              text: tabTitle.isNotEmpty ? tabTitle : hintText,
              textAlign: TextAlign.center,
              fontSize: FontSize.large,
              maxLines: 1,
              softWrap: false,
            ),
    );
  }

  Widget studyTab(StudyPostSecondaryTabType tabOption, String? tabTitle, int idx,
      StudyPostSecondaryTabType? showExpel) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Tab(
        child: tabOption == showExpel
            ? studyExpelIcon(tab: tabOption)
            : Row(
                children: [
                  _tabInput(context,
                      hintText: hintTextMap[tabOption] ?? AppLanguage.ingredients,
                      tabTitle: tabTitle ?? widget.post.secondaryTabName,
                      index: idx, onChange: (String value) {
                    switch (tabOption) {
                      case StudyPostSecondaryTabType.paragraph:
                        widget.post.secondaryTabParagraphName = value;
                        break;
                      case StudyPostSecondaryTabType.list:
                        widget.post.secondaryTabListName = value;
                        break;
                      case StudyPostSecondaryTabType.checklist:
                        widget.post.secondaryTabChecklistName = value;
                        break;
                      case StudyPostSecondaryTabType.table:
                        widget.post.secondaryTabTableName = value;
                        break;
                      default:
                    }
                    widget.onChangeStudy(widget.post);
                  }),
                  if (!widget.isPublished) ...[
                    TappableIcon(
                      Icons.cancel,
                      color: AppColors.stopAccent,
                      onTap: () {
                        widget.onShowExpel(tabOption);
                      },
                    ),
                  ]
                ],
              ),
      ),
    );
  }

  Widget studyExpelIcon({required StudyPostSecondaryTabType tab}) {
    return GestureDetector(
      onTap: () {
        widget.onTapExpel(tab);
      },
      child: Container(
        width: MediaQuery.of(context).size.width * .35,
        decoration: BoxDecoration(
          color: AppColors.stopAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(Dimensions.SMALL_CARD_ROUNDING),
        ),
        alignment: Alignment.center,
        child: TextDisplay(
          text: AppLanguage.sure,
          fontColor: FontColor.white,
          fontWeight: FontWeight.bold,
          fontSize: FontSize.xlarge,
        ),
      ),
    );
  }
}
