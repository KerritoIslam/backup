import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class StudyEditViewSecondaryInputSubTabs extends StatelessWidget {
  const StudyEditViewSecondaryInputSubTabs({super.key, required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      isScrollable: true,
      controller: controller,
      labelPadding: EdgeInsets.symmetric(horizontal: Dimensions.XXLARGE_MARGIN),
      indicator: BoxDecoration(),
      labelColor: FontColor.appAccent.color,
      unselectedLabelColor: FontColor.primary.color,
      labelStyle: TextStyle(
        fontSize: FontSize.normal.fontSize,
        fontWeight: FontWeight.bold,
      ),
      tabs: const [
        Tab(text: AppLanguage.paragraph),
        Tab(text: AppLanguage.list),
        Tab(text: AppLanguage.table),
      ],
    );
  }
}
