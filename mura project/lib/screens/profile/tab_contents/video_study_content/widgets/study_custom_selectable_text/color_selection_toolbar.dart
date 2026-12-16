import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_object.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';

class StudyCustomTextSelectionColorSelectionToolbar extends StatefulWidget {
  const StudyCustomTextSelectionColorSelectionToolbar({
    super.key,
    required this.study,
    required this.onChangeStyles,
    required this.selection,
    required this.anchorAbove,
    required this.anchorBelow,
    required this.position,
  });

  final StudyPost study;
  final Function(StudyPost) onChangeStyles;
  final CustomTextSelection selection;
  final Offset anchorAbove;
  final Offset anchorBelow;
  final Offset position;

  @override
  State<StudyCustomTextSelectionColorSelectionToolbar> createState() =>
      _StudyCustomTextSelectionColorSelectionToolbarState();
}

class _StudyCustomTextSelectionColorSelectionToolbarState
    extends State<StudyCustomTextSelectionColorSelectionToolbar> {
  static const double _kToolbarScreenPadding = 8.0;
  static const double _kToolbarHeight = 50;
  static const double _kToolbarWidth = 80;
  BorderRadius rounding = BorderRadius.circular(5);

  @override
  Widget build(BuildContext context) {
    final double paddingAbove = MediaQuery.of(context).padding.top + _kToolbarScreenPadding;
    final double availableHeight = widget.anchorAbove.dy - paddingAbove;
    final bool fitsAbove = _kToolbarHeight <= availableHeight;
    final Offset localAdjustment = Offset(_kToolbarScreenPadding, paddingAbove);
    final Offset adjustedAnchorAbove = Offset(widget.position.dx + 20, widget.anchorAbove.dy);

    return CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: adjustedAnchorAbove - localAdjustment,
        anchorBelow: widget.anchorBelow - localAdjustment,
        fitsAbove: fitsAbove,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: rounding,
          color: AppColors.black,
        ),
        height: _kToolbarHeight,
        width: _kToolbarWidth,
        child: Padding(
            padding: EdgeInsets.all(1),
            child: Column(children: [
              Expanded(
                  child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _colorIcon(
                    AppColors.studySelectionColorRed,
                    padding: EdgeInsets.only(right: 1),
                    onTap: () {
                      widget.study.mainTabContentColoredRed =
                          updateList(widget.study.mainTabContentColoredRed!, widget.selection);
                      widget.study.mainTabContentColoredYellow = updateList(
                          widget.study.mainTabContentColoredYellow!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredBlue = updateList(
                          widget.study.mainTabContentColoredBlue!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredGreen = updateList(
                          widget.study.mainTabContentColoredGreen!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredOrange = updateList(
                          widget.study.mainTabContentColoredOrange!, widget.selection,
                          removeOnly: true);
                      widget.onChangeStyles(widget.study);
                    },
                  ),
                  _colorIcon(
                    AppColors.studySelectionColorYellow,
                    padding: EdgeInsets.only(right: 1),
                    onTap: () {
                      widget.study.mainTabContentColoredRed = updateList(
                          widget.study.mainTabContentColoredRed!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredYellow =
                          updateList(widget.study.mainTabContentColoredYellow!, widget.selection);
                      widget.study.mainTabContentColoredBlue = updateList(
                          widget.study.mainTabContentColoredBlue!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredGreen = updateList(
                          widget.study.mainTabContentColoredGreen!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredOrange = updateList(
                          widget.study.mainTabContentColoredOrange!, widget.selection,
                          removeOnly: true);
                      widget.onChangeStyles(widget.study);
                    },
                  ),
                  _colorIcon(
                    AppColors.responseCard,
                    padding: EdgeInsets.zero,
                    onTap: () {
                      widget.study.mainTabContentColoredRed = updateList(
                          widget.study.mainTabContentColoredRed!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredYellow = updateList(
                          widget.study.mainTabContentColoredYellow!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredBlue =
                          updateList(widget.study.mainTabContentColoredBlue!, widget.selection);
                      widget.study.mainTabContentColoredGreen = updateList(
                          widget.study.mainTabContentColoredGreen!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredOrange = updateList(
                          widget.study.mainTabContentColoredOrange!, widget.selection,
                          removeOnly: true);
                      widget.onChangeStyles(widget.study);
                    },
                  )
                ],
              )),
              Space(customHeight: 1),
              Expanded(
                  child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _colorIcon(
                    AppColors.studySelectionColorGreen,
                    padding: EdgeInsets.only(right: 1),
                    onTap: () {
                      widget.study.mainTabContentColoredRed = updateList(
                          widget.study.mainTabContentColoredRed!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredYellow = updateList(
                          widget.study.mainTabContentColoredYellow!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredBlue = updateList(
                          widget.study.mainTabContentColoredBlue!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredGreen =
                          updateList(widget.study.mainTabContentColoredGreen!, widget.selection);
                      widget.study.mainTabContentColoredOrange = updateList(
                          widget.study.mainTabContentColoredOrange!, widget.selection,
                          removeOnly: true);
                      widget.onChangeStyles(widget.study);
                    },
                  ),
                  _colorIcon(
                    AppColors.studySelectionColorOrange,
                    padding: EdgeInsets.only(right: 1),
                    onTap: () {
                      widget.study.mainTabContentColoredRed = updateList(
                          widget.study.mainTabContentColoredRed!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredYellow = updateList(
                          widget.study.mainTabContentColoredYellow!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredBlue = updateList(
                          widget.study.mainTabContentColoredBlue!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredGreen = updateList(
                          widget.study.mainTabContentColoredGreen!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredOrange =
                          updateList(widget.study.mainTabContentColoredOrange!, widget.selection);
                      widget.onChangeStyles(widget.study);
                    },
                  ),
                  _colorIcon(
                    AppColors.black,
                    padding: EdgeInsets.zero,
                    onTap: () {
                      widget.study.mainTabContentColoredRed = updateList(
                          widget.study.mainTabContentColoredRed!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredYellow = updateList(
                          widget.study.mainTabContentColoredYellow!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredBlue = updateList(
                          widget.study.mainTabContentColoredBlue!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredGreen = updateList(
                          widget.study.mainTabContentColoredGreen!, widget.selection,
                          removeOnly: true);
                      widget.study.mainTabContentColoredOrange = updateList(
                          widget.study.mainTabContentColoredOrange!, widget.selection,
                          removeOnly: true);
                      widget.onChangeStyles(widget.study);
                    },
                  )
                ],
              )),
            ])),
      ),
    );
  }

  Widget _colorIcon(Color color, {required EdgeInsets padding, required VoidCallback onTap}) {
    return Expanded(
        child: Padding(
            padding: padding,
            child: TappableContainer(
              decoration: BoxDecoration(
                borderRadius: rounding,
                color: color,
              ),
              onTap: onTap,
            )));
  }

  List<int> updateList(List<int> origList, CustomTextSelection newSelection,
      {bool removeOnly = false}) {
    List<int> selectionList = newSelection.toIntList;
    if (removeOnly) {
      origList.removeWhere((index) => selectionList.contains(index));
    } else {
      bool alreadySelected = origList.any((index) => selectionList.contains(index));
      if (alreadySelected) {
        origList.removeWhere((index) => selectionList.contains(index));
      } else {
        origList.addAll(selectionList);
      }
    }
    return origList;
  }
}
