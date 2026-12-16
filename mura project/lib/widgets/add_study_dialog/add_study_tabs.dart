import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/text_display.dart';

class AddStudysDialogTabs extends StatefulWidget {
  const AddStudysDialogTabs({
    super.key,
    required this.yoursTab,
    required this.favedTab,
    required this.controller
  });

  final Widget yoursTab;
  final Widget favedTab;
  final TabController controller;

  @override
  State<AddStudysDialogTabs> createState() => _AddStudysDialogTabsState();
}

class _AddStudysDialogTabsState extends State<AddStudysDialogTabs> {

  @override
  void initState() {
    widget.controller.addListener(() {
      if (widget.controller.indexIsChanging) {
        setState((){});
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: Dimensions.TABBAR_HEIGHT,
          child: Align(
            alignment: Alignment.center,
            child: TabBar(
              isScrollable: true,
              controller: widget.controller,
              labelPadding: EdgeInsets.symmetric(horizontal: Dimensions.XXLARGE_MARGIN),
              indicator: BoxDecoration(),
              labelColor: FontColor.appAccent.color,
              unselectedLabelColor: FontColor.primary.color,
              labelStyle: TextStyle(
                fontSize: FontSize.normal.fontSize,
                fontWeight: FontWeight.bold,
              ),
              tabs: const [
                Tab(text: AppLanguage.yours),
                Tab(text: AppLanguage.faved),
              ],
            )
          )
        ),
        if (widget.controller.index == 0) ...[
          Expanded(
            child: widget.yoursTab
          ),
        ] else ...[
          Expanded(
            child: widget.favedTab
          )
        ]
      ]
    );
  }
}