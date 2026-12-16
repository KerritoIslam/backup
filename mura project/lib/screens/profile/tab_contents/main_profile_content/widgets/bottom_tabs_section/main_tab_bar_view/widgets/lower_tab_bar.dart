import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

List<Widget> lowerTabBar(List<Tab> tabTitles, List<Widget> tabContent, TabController controller,
    {double? labelPadding, required bool isGoalsTab}) {
    return [
    _tabBar(
        controller: controller,
        tabTitles: tabTitles,
        labelPadding: labelPadding,
        isGoalsTab: isGoalsTab),
      Expanded(
        child: TabBarView(
          controller: controller,
          children: tabContent,
        ),
      )
    ];
  }

Widget _tabBar(
    {required List<Tab> tabTitles,
    double? labelPadding,
    required TabController controller,
    required bool isGoalsTab}) {
    return Center(
        child: TabBar(
          indicator: BoxDecoration(),
          isScrollable: false,
          controller: controller,
          labelPadding: EdgeInsets.symmetric(horizontal: labelPadding ?? Dimensions.XXLARGE_MARGIN),
          labelColor: FontColor.appAccent.color,
          unselectedLabelColor: AppColors.feintDark,
          tabAlignment: TabAlignment.center,
          labelStyle: TextStyle(
            fontSize: FontSize.large.fontSize,
            fontWeight: FontWeight.bold,
          ),
          tabs: tabTitles,
        )
    );
  }