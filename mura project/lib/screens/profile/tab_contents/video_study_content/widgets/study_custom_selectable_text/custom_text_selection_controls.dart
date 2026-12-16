import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_object.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/full_toolbar.dart';

class CustomTextSelectionControls extends MaterialTextSelectionControls {
  CustomTextSelectionControls({
    Key? key,
    required this.study,
    required this.onChangeStyles,
    required this.allUserStudys,
    required this.userFavedStudys,
    required this.isPrimaryTab,
    this.isNonParagraph = false,
  });

  final StudyPost study;
  final Function(StudyPost) onChangeStyles;
  final List<StudyPost> allUserStudys;
  final List<StudyPost> userFavedStudys;
  final bool isPrimaryTab;
  final bool isNonParagraph;

  static const double _kToolbarContentDistanceBelow = 20.0;
  static const double _kToolbarContentDistance = 8.0;

  @override
  Widget buildToolbar(
    BuildContext context,
    Rect globalEditableRegion,
    double textLineHeight,
    Offset selectionMidpoint,
    List<TextSelectionPoint> endpoints,
    TextSelectionDelegate delegate,
    ValueListenable<ClipboardStatus>? clipboardStatus,
    Offset? lastSecondaryTapDownPosition,
  ) {
    final TextSelectionPoint startTextSelectionPoint = endpoints[0];
    final TextSelectionPoint endTextSelectionPoint =
        endpoints.length > 1 ? endpoints[1] : endpoints[0];
    final Offset anchorAbove = Offset(
        globalEditableRegion.left + selectionMidpoint.dx,
        globalEditableRegion.top +
            startTextSelectionPoint.point.dy -
            textLineHeight -
            _kToolbarContentDistance);
    final Offset anchorBelow = Offset(
      globalEditableRegion.left + selectionMidpoint.dx,
      globalEditableRegion.top + endTextSelectionPoint.point.dy + _kToolbarContentDistanceBelow,
    );

    CustomTextSelection selection = CustomTextSelection(
      start: delegate.textEditingValue.selection.start,
      end: delegate.textEditingValue.selection.end,
    );

    return FullStudyTextSelectionToolbar(
      delegate: delegate,
      anchorAbove: anchorAbove,
      anchorBelow: anchorBelow,
      clipboardStatus: clipboardStatus,
      handleCopy: canCopy(delegate) ? () => handleCopy(delegate) : null,
      handlePaste: canPaste(delegate) ? () => handlePaste(delegate) : null,
      handleSelectAll: canSelectAll(delegate) ? () => handleSelectAll(delegate) : null,
      study: study,
      onChangeStyles: onChangeStyles,
      selection: selection,
      selectionMidpoint: selectionMidpoint,
      allUserStudys: allUserStudys,
      userFavedStudys: userFavedStudys,
      isPrimaryTab: isPrimaryTab,
      isNonParagraph: isNonParagraph,
    );
  }
}
