import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class DialogTabs extends StatelessWidget {
  const DialogTabs({
    super.key,
    required this.controller,
    required this.tabContent
  });

  final TabController controller;
  final List<Tab> tabContent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .05,
      child: Center(
        child: TabBar(
          controller: controller,
          isScrollable: false,
          labelPadding: EdgeInsets.fromLTRB(Dimensions.LARGE_MARGIN, 0, Dimensions.LARGE_MARGIN, 0),
          indicator:  BoxDecoration(
            border: Border(
              bottom: BorderSide(width: 2, color: AppColors.white),
            )
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: FontColor.primary.color,
          labelStyle: TextStyle(
            fontSize: FontSize.normal.fontSize,
            fontWeight: FontWeight.bold,
          ),
          tabs: tabContent,
        )
      )
    );
  }
}