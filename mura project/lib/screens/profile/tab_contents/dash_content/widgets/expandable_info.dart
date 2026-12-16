import 'package:flutter/material.dart';
import 'package:mura/objects/eval.dart';
import 'package:mura/widgets/rating_icon.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';

class ExpandableInfo extends StatelessWidget {
  const ExpandableInfo({
    super.key,
    required this.title,
    this.value,
    this.unit,
    required this.onTap,
    required this.isExpanded,
    required this.subText,
    this.rating,
    this.outlineValues = false,
    this.noRatings = false,
    required this.fontSize
  });
  
  final String title;
  final String? value;
  final String? unit;
  final VoidCallback onTap;
  final bool isExpanded;
  final String subText;
  final Rating? rating;
  final bool noRatings;
  final bool outlineValues;
  final FontSize fontSize;

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double textBorderOffset = 3.5;
    return Column(
      children: [
        SizedBox(
          height: screenHeight * .06,
          child: TappableContainer(
            onTap: () => onTap(),
            child: rating == null
              ? Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: value,
                          style: TextStyle(
                            fontFamily: FontFamily.dashCredentials.name,
                            fontWeight: FontWeight.bold,
                            fontSize: FontSize.huge.fontSize,
                            color: FontColor.deepBlue.color,
                            shadows: outlineValues ? [
                              _shadowSide(Offset(-textBorderOffset, -textBorderOffset)),
                              _shadowSide(Offset(textBorderOffset, -textBorderOffset)),
                              _shadowSide(Offset(-textBorderOffset, textBorderOffset)),
                              _shadowSide(Offset(textBorderOffset, textBorderOffset)),
                            ] : null
                          )
                        ),
                        TextSpan(
                          text: unit != null ? " $unit" : null,
                          style: TextStyle(
                            fontFamily: FontFamily.dashCredentials.name,
                            fontSize: FontSize.normal.fontSize,
                            color: FontColor.darker.color
                          )
                        )
                      ]
                    )
                  )
                )
              : Container(
                  height: screenHeight * .05,
                  width: screenHeight * .05,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: UserRatingIcon(
                    rating: rating ?? Rating.neutral,
                  )
                ),
              )
            ),
        if (isExpanded)
          SizedBox(
            height: screenHeight * .035,
            child: Center(
              child: TextDisplay(
                text: subText,
                fontSize: FontSize.small,
                fontColor: FontColor.darker
              )
            )
          ),
        SizedBox(
          height: screenHeight * .04,
          child: TextDisplay(
            text: title,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            fontColor: FontColor.hintText
          )
        ),
      ]
    );
  }

  Shadow _shadowSide(Offset offset) =>
    Shadow( 
      offset: offset,
      color: Colors.white
    );
}