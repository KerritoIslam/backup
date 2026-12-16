import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/widgets/dialog_tabs.dart';

class ProgramPollTabs extends StatelessWidget {
  const ProgramPollTabs({
    super.key,
    required this.controller
  });

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return DialogTabs(
      controller: controller,
      tabContent: const [
        Tab(text: AppLanguage.questions),
        Tab(text: AppLanguage.aggregate),
        Tab(text: AppLanguage.villagers)
      ],
    );
  }
}