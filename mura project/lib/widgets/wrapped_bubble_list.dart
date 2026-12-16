import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/bubble_tag.dart';
import 'package:mura/widgets/text_display.dart';

class WrappedBubbleList extends StatelessWidget {
  const WrappedBubbleList({
    super.key,
    this.wrapAlignment = WrapAlignment.center,
    required this.labelList,
    required this.valueList,
    this.bubbleHeight = 20,
    this.bubbleWidth,
    this.fontSize,
    this.lastRowLength,
    this.lastRowBubbleWidth,
    this.fontHeight,
    this.color,
    this.border,
    this.horizontalPadding
  });

  final WrapAlignment wrapAlignment;
  final List<String> labelList;
  final List<dynamic> valueList;
  final double bubbleHeight;
  final double? bubbleWidth;
  final FontSize? fontSize;
  final int? lastRowLength;
  final double? lastRowBubbleWidth;
  final double? fontHeight;
  final Color? color;
  final Border? border;
  final double? horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: wrapAlignment,
      runAlignment: WrapAlignment.start,
      runSpacing: Dimensions.SLIM_MARGIN,
      crossAxisAlignment: WrapCrossAlignment.center,
      verticalDirection: VerticalDirection.down,
      children: List<Widget>.generate(
        labelList.length,
        (index) => Padding(
          padding: EdgeInsets.only(right: Dimensions.SLIM_MARGIN),
          child: SizedBox(
            height: bubbleHeight, 
            width: lastRowLength != null && (index >= (labelList.length - lastRowLength!))
              ? lastRowBubbleWidth : bubbleWidth,
              child: BubbleTag(
                text: labelList[index],
                fontSize: fontSize,
                fontHeight: fontHeight,
                useWrap: false,
                color: color,
                border: border,
                horizontalPadding: horizontalPadding,
            )
          )
        )
      )
    );
  }
}