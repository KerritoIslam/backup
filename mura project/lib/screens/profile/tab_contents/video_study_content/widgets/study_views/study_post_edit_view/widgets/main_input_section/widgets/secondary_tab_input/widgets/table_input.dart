import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_custom_selectable_text/custom_text_selection_controls.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewSecondaryTabTableInput extends StatefulWidget {
  const StudyEditViewSecondaryTabTableInput(
      {super.key, required this.post, this.onChangeTableEntries, required this.isPublished});

  final StudyPost post;
  final Function(List<List<String>>)? onChangeTableEntries;
  final bool isPublished;

  @override
  State<StudyEditViewSecondaryTabTableInput> createState() =>
      _StudyEditViewSecondaryTabTableInputState();
}

class _StudyEditViewSecondaryTabTableInputState extends State<StudyEditViewSecondaryTabTableInput> {
  List<List<String>> _tableEntries = [
    ["", ""],
    ["", ""]
  ];

  @override
  void initState() {
    if ((widget.post.secondaryTabTableEntries ?? []).isNotEmpty) {
      _tableEntries = widget.post.secondaryTabTableEntries!;
    }
    if (!widget.isPublished) {
      _onChanged();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: Dimensions.LARGE_MARGIN, bottom: Dimensions.XXLARGE_MARGIN),
      child: Table(
        border: TableBorder.all(width: 1, color: AppColors.black),
        children: List.generate(
          _tableEntries.length,
          (int indexRow) {
            bool isHeaderCell = indexRow == 0;
            return TableRow(
              decoration: BoxDecoration(
                color: isHeaderCell ? AppColors.glassColor : AppColors.white,
              ),
              children: List.generate(
                _tableEntries[0].length,
                (int indexCol) {
                  return TableCell(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
                      child: widget.isPublished
                          ? TextDisplay(
                              text: _tableEntries[indexRow][indexCol],
                              fontWeight: isHeaderCell ? FontWeight.bold : null)
                          : TextFormField(
                              initialValue: _tableEntries[indexRow][indexCol],
                              maxLines: 5,
                              minLines: 1,
                              style: TextStyle(fontWeight: isHeaderCell ? FontWeight.bold : null),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                              ),
                              onChanged: (String newValue) {
                                setState(() {
                                  _tableEntries[indexRow][indexCol] = newValue;
                                _onChanged();
                                widget.post.secondaryTabTableEntries = _tableEntries;
                                widget.onChangeTableEntries != null
                                    ? widget.onChangeTableEntries!(_tableEntries)
                                    : null;
                                });
                               
                              },
                              selectionControls: CustomTextSelectionControls(
                                study: widget.post,
                                onChangeStyles: (_) {},
                                allUserStudys: [],
                                userFavedStudys: [],
                                isPrimaryTab: false,
                                isNonParagraph: true,
                              ),
                            ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _onChanged() {
    int rowLength = _tableEntries.length;
    int colLength = _tableEntries[0].length;
    // Check if either of last 2 columns or rows are empty
    bool lastColEmpty = true;
    bool secondToLastColEmpty = true;
    for (List<String> e in _tableEntries) {
      if (lastColEmpty && e[colLength - 1].isNotEmpty) {
        lastColEmpty = false;
      }
      if (secondToLastColEmpty && colLength >= 2 && e[colLength - 2].isNotEmpty) {
        secondToLastColEmpty = false;
      }
    }
    bool lastRowEmpty = !_tableEntries[rowLength - 1].any((e) => e.isNotEmpty);
    bool secondToLastRowEmpty = true;
    if (rowLength >= 2) {
      secondToLastRowEmpty = !_tableEntries[rowLength - 2].any((e) => e.isNotEmpty);
    }

    // Add a row or column if last is not empty
    if (!lastRowEmpty && rowLength < 21) {
      _tableEntries.add(List.generate(colLength, (index) => ""));
    }
    if (!lastColEmpty && colLength < 3) {
      for (List<String> row in _tableEntries) {
        row.add("");
      }
    }
    // Remove last row or column if last 2 rows or columns are both empty
    if (rowLength > 2 && lastRowEmpty && secondToLastRowEmpty) {
      _tableEntries.removeAt(rowLength - 1);
    }
    if (_tableEntries[0].length > 2 && lastColEmpty && secondToLastColEmpty) {
      for (List<String> row in _tableEntries) {
        row.removeAt(row.length - 1);
      }
    }
  }
}
