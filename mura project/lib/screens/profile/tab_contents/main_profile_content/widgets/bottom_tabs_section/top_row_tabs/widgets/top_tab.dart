import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';

class TopTab extends StatelessWidget {
  const TopTab({
    super.key,
    required this.height,
    required this.text,
    required this.isSelected,
    this.options
  });

  final double height;
  final String text;
  final bool isSelected;
  final Widget? options;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Container(
        height: height,
        width:double.infinity/2,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.offWhite.withOpacity(0.9) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: TextDisplay(
                  text: text.toUpperCase(),
                  textAlign: TextAlign.center,
                  fontFamily: FontFamily.profileHeader,
                  fontWeight: FontWeight.w600,
                  fontSize: FontSize.header,
                  fontColor: FontColor.appAccent,
                ),
              )
            ),
            if (options != null)
              options!
          ],
        )
      )
    );
  }
}