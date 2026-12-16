import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class ShowMoreTextDisplayByNumLines extends StatefulWidget {
  const ShowMoreTextDisplayByNumLines({
    super.key,
    required this.startMaxLines,
    required this.fullText,
    this.fontSize = FontSize.normal,
    this.lineHeight = 1,
    this.retractable = false,
    this.inlineMore = true,
    this.moreTextFontColor = FontColor.primary,
    this.moreText = AppLanguage.ellipseMore,
    this.fontColor = FontColor.black,
    this.moreTextFontSize = FontSize.normal,
    this.boldedPhrases
  });

  final int startMaxLines;
  final String fullText;
  final FontSize fontSize;
  final double lineHeight;
  final bool retractable;
  final bool inlineMore;
  final String moreText;
  final FontColor fontColor;
  final FontColor moreTextFontColor;
  final FontSize moreTextFontSize;
  final List<String>? boldedPhrases;

  @override
  State<ShowMoreTextDisplayByNumLines> createState() => _ShowMoreTextDisplayByNumLinesState();
}

class _ShowMoreTextDisplayByNumLinesState extends State<ShowMoreTextDisplayByNumLines> {
  bool _showingMore = false;

  @override
  Widget build(BuildContext context) {

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _mainTextContent,
        if (_showExpanderText && !widget.inlineMore)
        Align(
          alignment: Alignment.bottomLeft,
          child: TappableText(
            text: _expandText,
            fontColor: widget.moreTextFontColor,
            onTap: _onTapExpander,
            fontSize: widget.moreTextFontSize,
          ),
          )
      ]
    );
  }

  Widget get _mainTextContent => 
    Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [ 
        Expanded(
          child: TextDisplay(
            text: widget.fullText,
            fontSize: widget.fontSize,
            fontHeight: widget.lineHeight,
            fontColor: widget.fontColor,
            softWrap: true,
            maxLines: _showingMore ? 100 : widget.startMaxLines,
            overflow: TextOverflow.ellipsis,
            boldedPhrases: widget.boldedPhrases
          )
        ),
        if (_showExpanderText && widget.inlineMore)
          TappableText(
            text: _expandText,
            fontColor: widget.moreTextFontColor,
            onTap: _onTapExpander,
            fontSize: widget.moreTextFontSize,
          )
      ]
    );

  String get _expandText => _showingMore ? AppLanguage.ellipseLess : widget.moreText;

  void _onTapExpander() => setState(() => _showingMore = !_showingMore);

  bool get _showExpanderText => _isOverflowing && (!_showingMore || widget.retractable);

  bool get _isOverflowing {
    final textPainter = TextPainter(
      text: TextSpan(text: widget.fullText, style: TextStyle(fontSize: widget.fontSize.fontSize)),
      maxLines: widget.startMaxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: MediaQuery.sizeOf(context).width - (2 * Dimensions.LARGE_SPACE));

    return textPainter.didExceedMaxLines;
  }
}