import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/objects/study_cite.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/text_display.dart';

class StudyStylableTextFieldController extends TextEditingController {
  StudyStylableTextFieldController({
    required this.study,
    required this.isPrimary,
    this.isEditor = false,
    super.text
  });

  final StudyPost study;
  final bool isPrimary;
  final bool isEditor;

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    return applyAllStyleSpans(text,
      study: study,
      isPrimary: isPrimary,
      isEditor: isEditor
    );
  }

  static TextSpan applyAllStyleSpans(text, {
    required StudyPost study,
    required bool isPrimary,
    required bool isEditor,
    List<UserInfo>? citedStudyAuthorsUserInfos
  }) {
    List<InlineSpan> textSpanChildren = <InlineSpan>[];
    for (int x = 0; x < text.length; x++) {
      textSpanChildren
          .add(TextSpan(text: text[x], style: TextStyle(fontSize: FontSize.xlarge.fontSize)));
    }
    Map<int, String> finalInlineCitationMap = {};
    if (!isEditor && citedStudyAuthorsUserInfos != null && citedStudyAuthorsUserInfos.isNotEmpty) {
      Map<int, List<String>> inlineCitationMap = {};
      (isPrimary ? study.mainTabContentCites : study.secondaryTabParagraphCites)!
        .sort((a, b) => a.selection[a.selection.length - 1]
        .compareTo(b.selection[b.selection.length - 1]));
      for (StudyCite cite in (isPrimary ? study.mainTabContentCites : study.secondaryTabParagraphCites)!) {
        int lastIndex = cite.selection[cite.selection.length - 1];
        UserInfo auth = citedStudyAuthorsUserInfos.firstWhere((user) => user.userId == cite.studyAuthor);
        String authName = auth.generateFullName(andTitle: true, lastInitialOnly: true, andMiddleInitial: false);
        if (inlineCitationMap.keys.contains(lastIndex)) {
          if (!inlineCitationMap[lastIndex]!.contains(authName)) {
            inlineCitationMap[lastIndex]!.add(authName);
          }
        } else {
          inlineCitationMap[lastIndex] = [authName];
        }
      }
      int count = 1;
      for (MapEntry entry in inlineCitationMap.entries) {
        String inlineCiteText = " (${entry.value.join(', ')})";
        finalInlineCitationMap[entry.key + count] = inlineCiteText;
        textSpanChildren.insert(
          entry.key + count,
          WidgetSpan(
            child: Transform.translate(
              offset: const Offset(2, -6),
              child: Text(
                inlineCiteText,
                textScaler: TextScaler.linear(0.7),
              ),
            ),
          )
        );
        count++;
      }
    }

    if (isPrimary) {
      // Add Bold styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentBolded ?? [],
        styleToAdd: TextStyle(fontWeight: FontWeight.bold),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add underline styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentUnderlined ?? [],
        styleToAdd: TextStyle(decoration: TextDecoration.underline),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add titled styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentTitled ?? [],
        styleToAdd: TextStyle(fontSize: FontSize.xlarge.fontSize),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add italic styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentItaliced ?? [],
        styleToAdd: TextStyle(fontStyle: FontStyle.italic),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add color red styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentColoredRed ?? [],
        styleToAdd: TextStyle(color: Colors.red),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add color yellow styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentColoredYellow ?? [],
        styleToAdd: TextStyle(color: Colors.yellow),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add color blue styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentColoredBlue ?? [],
        styleToAdd: TextStyle(color: Colors.blue),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add color green styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentColoredGreen ?? [],
        styleToAdd: TextStyle(color: Colors.green),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add color orange styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentColoredOrange ?? [],
        styleToAdd: TextStyle(color: Colors.orange),
        finalInlineCitationMap: finalInlineCitationMap
      );
      // Add striked styles
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: study.mainTabContentStriked ?? [],
        styleToAdd: TextStyle(decoration: TextDecoration.lineThrough),
        finalInlineCitationMap: finalInlineCitationMap
      );
    }

    if (isEditor) {
      // Add highlights for cited sections
      List<int> citedIndices = [];
      for (StudyCite cite in (isPrimary ? study.mainTabContentCites! : study.secondaryTabParagraphCites!)) {
        citedIndices.addAll(cite.selection);
      }
      citedIndices.toSet();
      textSpanChildren = addStyleToSpans(
        children: textSpanChildren,
        indexesToAddto: citedIndices,
        styleToAdd: TextStyle(backgroundColor: AppColors.glassColor),
        finalInlineCitationMap: finalInlineCitationMap
      );
    }

    return TextSpan(
      style: TextStyle(
        color: AppColors.black,
        fontSize: FontSize.large.fontSize,
        fontFamily: FontFamily.primary.name
      ),
      children: textSpanChildren
    );
  }

  static List<InlineSpan> addStyleToSpans({
    required List<InlineSpan> children,
    required List<int> indexesToAddto,
    required TextStyle styleToAdd,
    required Map<int, String> finalInlineCitationMap
  }) {
    int numStyledAlready = 0;
    for (int x = 0; x < children.length; x++) {
      int indexAddition = 0;
      for (MapEntry<int, String> entry in finalInlineCitationMap.entries) {
        if (entry.key < x) {
          indexAddition += 1;
        }
      }
      if (indexesToAddto.contains(x - indexAddition) && numStyledAlready < indexesToAddto.length) {
        if (children[x] is TextSpan) {
          TextStyle merged = children[x].style!.merge(styleToAdd);
          children[x] = TextSpan(text: (children[x] as TextSpan).text, style: merged);
          numStyledAlready++;
        }
      }
    }
    return children;
  }
}

// Any text between double pipes will be boldened ||BOLD_TEXT_HERE||
class BoldableTextFieldController extends TextEditingController {
  BoldableTextFieldController({required this.textToBold,this.isUnderline = true});

  String textToBold;
  bool isUnderline = true;

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final List<InlineSpan> textSpanChildren = <InlineSpan>[];

    text.splitMapJoin(
      (RegExp(textToBold)),
      onMatch: (Match match) {
        final String? textPart = match.group(0);
        if (textPart == null) return '';
        _addTextSpan(textSpanChildren, textPart, TextStyle(fontWeight: FontWeight.bold));
        return '';
      },
      onNonMatch: (String text) {
        _addTextSpan(textSpanChildren, text, TextStyle(decoration:isUnderline ? TextDecoration.underline : TextDecoration.none,));
        return '';
      },
    );

    return TextSpan(style: style, children: textSpanChildren);
  }

  void _addTextSpan(
    List<InlineSpan> textSpanChildren,
    String? textToBeStyled,
    TextStyle style
  ) {
    textSpanChildren.add(
      TextSpan(
        text: textToBeStyled,
        style: style,
      ),
    );
  }
}

extension TextEditingControllerExtension on TextEditingController {
  void insertNewLine() {
    final text = this.text;
    final selection = this.selection;
    final newText = text.replaceRange(selection.start, selection.end, '\n');

    this.text = newText;

    // Move the cursor to the next line
    this.selection = selection.copyWith(
      baseOffset: selection.baseOffset + 1,
      extentOffset: selection.extentOffset + 1,
    );
  }
}