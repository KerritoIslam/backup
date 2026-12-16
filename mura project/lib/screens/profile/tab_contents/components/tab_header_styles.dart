import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/text_display.dart';

class TabHeaderContainer extends StatelessWidget {
  const TabHeaderContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .07,
      decoration: BoxDecoration(
        color: AppColors.offWhite.withOpacity(0.9),
        borderRadius:  BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.appBarShadow.withOpacity(0.3),
            offset: Offset(0, 5.0),
            blurRadius: 5.0,
            spreadRadius: 3.0
          )
        ]
      ),
      child: child
    );
  }
}

class TabHeaderText extends StatelessWidget {
  const TabHeaderText({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextDisplay(
        text: text,
        textAlign: TextAlign.center,
        fontFamily: FontFamily.profileHeader,
        fontWeight: FontWeight.w600,
        fontSize: FontSize.header,
        fontColor: FontColor.appAccent,
      ),
    );
  }
}