import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/study_cite.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/cite_study_dialog.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/color_selection_toolbar.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_object.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_toolbar.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_toolbar_list_item.dart';
import 'package:mura/widgets/text_display.dart';

class FullStudyTextSelectionToolbar extends StatefulWidget {
  const FullStudyTextSelectionToolbar({
    super.key,
    required this.delegate,
    required this.anchorAbove,
    required this.anchorBelow,
    required this.clipboardStatus,
    required this.handleCopy,
    required this.handlePaste,
    required this.handleSelectAll,
    required this.study,
    required this.onChangeStyles,
    required this.selectionMidpoint,
    required this.selection,
    required this.allUserStudys,
    required this.userFavedStudys,
    required this.isPrimaryTab,
    required this.isNonParagraph
  });

  final TextSelectionDelegate delegate;
  final Offset anchorAbove;
  final Offset anchorBelow;
  final ValueListenable<ClipboardStatus>? clipboardStatus;
  final VoidCallback? handleCopy;
  final VoidCallback? handlePaste;
  final VoidCallback? handleSelectAll;
  final StudyPost study;
  final Function(StudyPost) onChangeStyles;
  final Offset selectionMidpoint;
  final CustomTextSelection selection;
  final List<StudyPost> allUserStudys;
  final List<StudyPost> userFavedStudys;
  final bool isPrimaryTab;
  final bool isNonParagraph;

  @override
  State<FullStudyTextSelectionToolbar> createState() => _FullStudyTextSelectionToolbarState();
}

class _FullStudyTextSelectionToolbarState extends State<FullStudyTextSelectionToolbar> {
  bool _showColorPopUp = false;
  final GlobalKey _colorIconKey = GlobalKey();
  
  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    return Stack(
      children: [
        Visibility(
          visible: _showColorPopUp,
          child: StudyCustomTextSelectionColorSelectionToolbar(
            study: widget.study,
            onChangeStyles: widget.onChangeStyles,
            selection: widget.selection,
            anchorAbove: widget.anchorAbove,
            anchorBelow: widget.anchorBelow,
            position: _colorIconPosition()
          )
        ),
        CustomSelectionToolbar(
          anchorAbove: widget.anchorAbove,
          anchorBelow: widget.anchorBelow,
          children: [
            if (widget.isPrimaryTab) ...[
              _textListItem(
                "B",
                widget.delegate,
                bold: true,
                onTap: () {
                  widget.study.mainTabContentBolded = updateList(widget.study.mainTabContentBolded!, widget.selection);
                  widget.onChangeStyles(widget.study);
                },
                isActive: _isActive(widget.study.mainTabContentBolded!, widget.selection),
                roundLeft: true,
              ),
              _iconListItem(
                Icons.format_underline,
                widget.delegate,
                onTap: () {
                  widget.study.mainTabContentUnderlined = updateList(widget.study.mainTabContentUnderlined!, widget.selection);
                  widget.onChangeStyles(widget.study);
                },
                isActive: _isActive(widget.study.mainTabContentUnderlined!, widget.selection)
              ),
              _iconListItem(
                Icons.title,
                widget.delegate,
                onTap: () {
                  widget.study.mainTabContentTitled = updateList(widget.study.mainTabContentTitled!, widget.selection);
                  widget.onChangeStyles(widget.study);
                },
                isActive: _isActive(widget.study.mainTabContentTitled!, widget.selection)
              ),
              _iconListItem(
                Icons.format_italic,
                widget.delegate,
                onTap: () {
                  widget.study.mainTabContentItaliced = updateList(widget.study.mainTabContentItaliced!, widget.selection);
                  widget.onChangeStyles(widget.study);
                },
                isActive: _isActive(widget.study.mainTabContentItaliced!, widget.selection)
              ),
              _imageListItem(
                Assets.study_color_icon,
                widget.delegate,
                key: _colorIconKey,
                noActiveOnTap: true,
                onTap: (){
                  setState(() => _showColorPopUp = !_showColorPopUp);
                },
                isActive: _isActive(widget.study.mainTabContentColoredRed!, widget.selection)
                  || _isActive(widget.study.mainTabContentColoredYellow!, widget.selection)
                  || _isActive(widget.study.mainTabContentColoredBlue!, widget.selection)
                  || _isActive(widget.study.mainTabContentColoredGreen!, widget.selection)
                  || _isActive(widget.study.mainTabContentColoredOrange!, widget.selection)
              ),
              _iconListItem(
                Icons.strikethrough_s,
                widget.delegate,
                onTap: () {
                  widget.study.mainTabContentStriked = updateList(widget.study.mainTabContentStriked!, widget.selection);
                  widget.onChangeStyles(widget.study);
                },
                isActive: _isActive(widget.study.mainTabContentStriked!, widget.selection)
              ),
            ],
            if (!widget.isNonParagraph)
              _textListItem(
                "Cite",
                widget.delegate,
                onTap: () => _onCiteTap(userModel),
                isActive: _containsExactCiteSelectionMatch,
                isInactive: _containsPartialCiteSelectionMatch,
                noActiveOnTap: true,
              ),
            _textListItem(
              "CC",
              widget.delegate,
              noActiveOnTap: true,
              onTap: () => widget.handleCopy != null ? widget.handleCopy!() : null
            ),
            _textListItem(
              "PP",
              widget.delegate,
              isActive: widget.clipboardStatus?.value == ClipboardStatus.pasteable,
              onTap: () => widget.handlePaste != null ? widget.handlePaste!() : null,
            ),
            _textListItem(
              "Select All",
              widget.delegate,
              isActive: false,
              noActiveOnTap: true,
              onTap: () => widget.handleSelectAll != null ? widget.handleSelectAll!() : null,
              roundRight: true
            ),
          ],
        )
      ]
    );
  }

  bool get _containsExactCiteSelectionMatch => (widget.isPrimaryTab ? widget.study.mainTabContentCites : widget.study.secondaryTabParagraphCites)!
    .any((cite) => ListEquality().equals(cite.selection, widget.selection.toIntList));

  bool get _containsPartialCiteSelectionMatch => (widget.isPrimaryTab ? widget.study.mainTabContentCites : widget.study.secondaryTabParagraphCites)!
    .any((cite) => cite.selection.any((index) => widget.selection.toIntList.contains(index)) 
      && !ListEquality().equals(cite.selection, widget.selection.toIntList));

  Offset _colorIconPosition() {
    if (_colorIconKey.currentContext != null) {
      RenderBox box = _colorIconKey.currentContext!.findRenderObject() as RenderBox;
      return box.localToGlobal(Offset.zero);
    } else {
      return Offset(0, 0);
    }
  }

  List<int> updateList(List<int> origList, CustomTextSelection newSelection) {
    List<int> selectionList = newSelection.toIntList;
    bool alreadySelected = origList.any((index) => selectionList.contains(index));
    if (alreadySelected) {
      origList.removeWhere((index) => selectionList.contains(index));
    } else {
      origList.addAll(selectionList);
    }
    return origList;
  }

  bool _isActive(List<int> list, CustomTextSelection selection) => 
    list.any((index) => index >= selection.start && index <= selection.end);

  void _onCiteTap(UserModel userModel) {
    citeStudysDialog(
      context,
      onCiteSubmit: _onCiteSubmit,
      post: widget.study,
      allUserStudys: widget.allUserStudys,
      userFavedStudys: widget.userFavedStudys,
      textSelection: widget.selection.toIntList,
      userModel: userModel,
      isPrimaryTab: widget.isPrimaryTab
    );
  }

  void _onCiteSubmit(List<StudyPost> studys) {
    List<int> selectionList = widget.selection.toIntList;

    List<StudyPost> newlySelected = studys.where((study) => 
      !(widget.isPrimaryTab ? widget.study.mainTabContentCites : widget.study.secondaryTabParagraphCites)!
      .any((cite) => alreadyCitedBool(cite, study.id!, selectionList))).toList();
    List<String> unSelected = (widget.isPrimaryTab ? widget.study.mainTabContentCites : widget.study.secondaryTabParagraphCites)!
      .where((cite) => cite.selection.any((index) => selectionList.contains(index) && !studys.map((e) => e.id!).contains(cite.studyId)))
      .map((e) => e.studyId).toList();

    for (String studyId in unSelected) {
      (widget.isPrimaryTab ? widget.study.mainTabContentCites : widget.study.secondaryTabParagraphCites)!
        .removeWhere((cite) => alreadyCitedBool(cite, studyId, selectionList));
    } 
    for (StudyPost study in newlySelected) {
      (widget.isPrimaryTab ? widget.study.mainTabContentCites : widget.study.secondaryTabParagraphCites)!.add(
        StudyCite(
          selection: selectionList,
          studyId: study.id!,
          studyAuthor: study.author
        )
      );
    }
    widget.onChangeStyles(widget.study);
  }

  bool alreadyCitedBool(StudyCite cite, String studyId, List<int> selectionList) => 
    cite.studyId == studyId && cite.selection.any((index) => selectionList.contains(index));

  Widget _textListItem(
    String text,
    TextSelectionDelegate delegate, {
      bool bold = false,
      required Function() onTap,
      bool isActive = false,
      bool isInactive = false,
      bool roundLeft = false,
      bool roundRight = false,
      bool noActiveOnTap = false
    }) =>
    CustomTextSelectionToolbarListItem(
      listItem: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.SLIM_MARGIN,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
            decoration: TextDecoration.none,
            fontFamily: FontFamily.primary.name
          )
        )
      ),
      onTap: !isInactive ? onTap : (){},
      isActive: isActive,
      isInactive: isInactive,
      roundLeft: roundLeft,
      roundRight: roundRight,
      delegate: delegate,
      noActiveOnTap: noActiveOnTap,
    );

  Widget _iconListItem(IconData icon, TextSelectionDelegate delegate, {required Function() onTap, bool isActive = false, bool roundLeft = false, bool roundRight = false}) =>
    CustomTextSelectionToolbarListItem(
      listItem: Padding(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
        child: Icon(
          icon,
          color: AppColors.white,
          size: 22,
        ),
      ),
      onTap: onTap,
      isActive: isActive,
      roundLeft: roundLeft,
      roundRight: roundRight,
      delegate: delegate
    );

  Widget _imageListItem(
    String path,
    TextSelectionDelegate delegate, {
      required Function() onTap,
      bool isActive = false,
      bool roundLeft = false,
      bool roundRight = false,
      GlobalKey? key,
      bool noActiveOnTap = false
    }) => 
    CustomTextSelectionToolbarListItem(
      key: key,
      listItem: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.THIN_MARGIN,
          vertical: Dimensions.SLIM_MARGIN
        ),
        child: Image.asset(
          path,
        )
      ),
      onTap: onTap,
      isActive: isActive,
      roundLeft: roundLeft,
      roundRight: roundRight,
      delegate: delegate,
      noActiveOnTap: noActiveOnTap,
    );
}