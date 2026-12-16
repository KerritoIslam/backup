import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class ShowMoreTextDisplayByCharLength extends StatefulWidget {
  const ShowMoreTextDisplayByCharLength(
      {super.key,
      required this.cutoffTextLength,
      required this.fullText,
      this.fontSize = FontSize.normal,
      this.lineHeight = 1,
      this.retractable = false,
      this.inlineMore = true,
      this.moreText = AppLanguage.ellipseMore,
      this.moreTextFontSize = FontSize.normal});

  final int cutoffTextLength;
  final String fullText;
  final FontSize fontSize;
  final double lineHeight;
  final bool retractable;
  final bool inlineMore;
  final String moreText;
  final FontSize moreTextFontSize;

  @override
  State<ShowMoreTextDisplayByCharLength> createState() => _ShowMoreTextDisplayByCharLengthState();
}

class _ShowMoreTextDisplayByCharLengthState extends State<ShowMoreTextDisplayByCharLength> {
  bool _showingMore = false;
  String _firstHalfText = "";
  String _secondHalfText = "";

  @override
  Widget build(BuildContext context) {
    int contentLength = widget.fullText.length;
    _firstHalfText = widget.fullText.substring(
        0, contentLength > widget.cutoffTextLength ? widget.cutoffTextLength : contentLength);
    if (contentLength > widget.cutoffTextLength) {
      _secondHalfText = widget.fullText.substring(widget.cutoffTextLength, contentLength);
    }

    return Column(children: [
      _mainTextContent,
      if (_showExpanderText && !widget.inlineMore)
        Align(
          alignment: Alignment.centerRight,
          child: TappableText(
            text: _expandText,
            onTap: _onTapExpander,
            fontSize: widget.moreTextFontSize,
          ),
        )
    ]);
  }

  Widget get _mainTextContent => RichText(
        textAlign: TextAlign.start,
        text: TextSpan(
            style: TextStyle(
                color: FontColor.primary.color,
                fontFamily: FontFamily.primary.name,
                height: widget.lineHeight),
            children: [
              TextSpan(
                  text: _firstHalfText + (_showingMore ? _secondHalfText : ""),
                  style: TextStyle(fontSize: widget.fontSize.fontSize)),
              if (_showExpanderText)
                TextSpan(
                  text: widget.inlineMore
                      ? _expandText
                      : !_showingMore
                          ? "..."
                          : "",
                  style: TextStyle(fontSize: widget.moreTextFontSize.fontSize),
                  recognizer: TapGestureRecognizer()
                    ..onTap = widget.inlineMore ? _onTapExpander : null,
                ),
            ]),
      );

  String get _expandText => _showingMore ? AppLanguage.ellipseLess : widget.moreText;

  void _onTapExpander() => setState(() => _showingMore = !_showingMore);

  bool get _showExpanderText => _secondHalfText.isNotEmpty && (!_showingMore || widget.retractable);
}
