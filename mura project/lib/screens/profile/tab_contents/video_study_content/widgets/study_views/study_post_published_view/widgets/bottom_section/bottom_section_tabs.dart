import 'package:flutter/material.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/text_display.dart';

class StudyPublishedViewBottomSectionTabs extends StatelessWidget {
  const StudyPublishedViewBottomSectionTabs({
    super.key,
    required this.post,
    required this.controller
  });

  final StudyPost post;
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    Database database = Database(userId: "");
    return SizedBox(
      width: double.infinity,
      height: Dimensions.TABBAR_HEIGHT,
      child: Align(
        alignment: Alignment.center,
        child: TabBar(
          isScrollable: true,
          controller: controller,
          indicator: BoxDecoration(),
          labelColor: FontColor.appAccent.color,
          unselectedLabelColor: FontColor.primary.color,
          labelStyle: TextStyle(
            fontSize: FontSize.normal.fontSize,
            fontWeight: FontWeight.bold,
          ),
          tabs: [
            if (post.recommendedStudys!.isNotEmpty)
              Tab(text: AppLanguage.recommended),
            if (post.hasReferences)
              Tab(text: AppLanguage.references),
            DatabaseWidget(
              databaseCall: database.downloadResponses(
                objectUserId: post.author,
                objectId: post.id!,
                type: VillageReplyType.study
              ),
              downloadMethod: DownloadMethod.stream,
              isDownloadingCollection: true,
              pageGenerator: (rawData) {
                int numResponses = 0;
                numResponses = rawData[AppConstants.content].length;
                return Tab(
                  text: (post.isOpenChat! ? AppLanguage.response : AppLanguage.proResponse) + 
                    (numResponses != 0 ? " (${numResponses.thousandsRoundedtoHundredths})" : "")
                );
              },
            )
          ],
        )
      )
    );
  }
}