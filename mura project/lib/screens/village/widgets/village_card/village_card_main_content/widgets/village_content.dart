import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/checklist.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/widgets/response_input.dart';
import 'package:mura/widgets/text_display.dart';

class VillageContent extends StatefulWidget {
  const VillageContent({
    super.key,
    this.isResponseToResponse = false,
    required this.post,
    this.isEdit = false,
    this.onSaveEdit,
    this.isBcast = false,
    this.isResponse = false,
    required this.checklist,
  });
  
  final bool isResponse;
  final bool isResponseToResponse;
  final VillagePost post;
  final bool isEdit;
  final Function(String)? onSaveEdit;
  final bool isBcast;
  final Checklist checklist;

  @override
  State<VillageContent> createState() => _VillageContentState();
}

class _VillageContentState extends State<VillageContent> {
  String firstHalfText = "";
  String secondHalfText = "";
  bool showingMore = false;
  String textToShow = "";

  @override
  Widget build(BuildContext context) {
    int cutoffTextLength = 135;
    int contentLength = widget.post.content.length;
    firstHalfText = widget.post.content.substring(0, contentLength > cutoffTextLength ? cutoffTextLength : contentLength);
    if (contentLength > cutoffTextLength) secondHalfText = widget.post.content.substring(cutoffTextLength, contentLength);
    return widget.isEdit
      ? ResponseInput(
        isResponse: widget.isResponse,
        isReply: widget.isResponseToResponse,
        onChange: (String text) => widget.onSaveEdit!(text),
        responseToResponse: false,
        initText: widget.post.content,
            isEdit: true,
            checklist: widget.checklist,
      )
      : Padding(
        padding: EdgeInsets.only(
          left: widget.isBcast ? Dimensions.LARGE_MARGIN + 8.0 : 8.0,
          right: widget.isBcast ? Dimensions.LARGE_MARGIN : 0,
          top: 4
        ),
        child: RichText(
          textAlign: TextAlign.start,
          text: TextSpan(
            style: TextStyle(
              fontFamily: FontFamily.primary.name,
              color: FontColor.black.color,
              fontSize: (widget.isBcast) ? FontSize.large.fontSize : FontSize.xlarge.fontSize),
            children: [
            TextSpan(text: firstHalfText + (showingMore ? secondHalfText : "")),
            if (secondHalfText.isNotEmpty && !showingMore)
              TextSpan(
                text: AppLanguage.ellipseMore,
                style: TextStyle(
                  color: AppColors.mainAccent,
                  fontSize: FontSize.large.fontSize,
                  fontWeight: FontWeight.bold
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => setState(() => showingMore = true),
              ),
          ]
        ),
      )
    );
  }
}