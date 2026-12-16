import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/space.dart';

class InfoTag extends StatelessWidget {
  const InfoTag({super.key, required this.value, required this.keyText,});
  final String value;
  final String keyText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * Dimensions.SESHVIEW_DD_PARTITION_WIDTH_FACTOR,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Spacer(),
          FittedBox(
            child: TextDisplay(
              text: value,
              fontColor: FontColor.button,
              fontSize: FontSize.xxlarge,
              fontWeight: FontWeight.w600
            ),
          ),
          Space(spacing: Spacing.small,),
          TextDisplay(
            text: keyText,
            fontColor: FontColor.button,
            fontSize: FontSize.small,
            fontWeight: FontWeight.bold,
          ),
          Space(spacing: Spacing.small),
        ],
      ),
    );
  }
}