import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/fave.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/upcoming_tab_content/widgets/fave_list/fave_list_view.dart';
import 'package:mura/widgets/loading_indicator.dart';

import '../upcoming_tab_empty_faves.dart';

class FaveList extends StatefulWidget {
  const FaveList({
    super.key,
    required this.userInfo,
    this.scrollController,
  });

  final UserInfo userInfo;
  final ScrollController? scrollController;

  @override
  State<FaveList> createState() => _FaveListState();
}

class _FaveListState extends State<FaveList> {
  late Database database;
  late final PaginationService paginationService;
  
  @override
  void initState() {
    database = Database(userId: widget.userInfo.userId);
    paginationService = PaginationService(
        query: database.getUpcomingFaves(queryFilter: (collection) => collection.orderBy(AppConstants.faveDate, descending: true)),
        itemsPerPage: 20);
    super.initState();
  }

  @override
  void dispose() {
    paginationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InfiniteScrollListView<Map<String, dynamic>>(
      paginationService: paginationService,
      scrollController: widget.scrollController,
      emptyListWidget: UpcomingTabEmptyFaves(),
      itemBuilder: (data, index, _) {
        final Fave fave = Fave.fromMap(data);
        return StreamBuilder<dynamic>(
            stream: faveStream(fave),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return LoadingIndicator();
              if (snapshot.data != null) {
                final rawData = DatabaseCleaningMethods.purifyDatabaseSnapshot(snapshot.data!);
                if (rawData.isNotEmpty) {
                  switch (fave.type) {
                    case FaveType.sesh:
                      fave.sesh = Sesh.fromMap(rawData);
                      break;
                    case FaveType.program:
                      fave.program = Program.fromMap(rawData);
                      break;
                    case FaveType.video:
                      fave.video = Video.fromMap(rawData);
                      break;
                    case FaveType.study:
                      fave.study = StudyPost.fromMap(rawData);
                      break;
                  }
                }
              }
              return FaveListView(fave: fave, userInfo: widget.userInfo);
            });
      },
    );
  }

  Stream? faveStream(Fave fave) {
    switch (fave.type) {
      case FaveType.sesh:
        return database.downloadSeshStream(fave.id);
      case FaveType.program:
        return database.downloadProgramStream(fave.id);
      case FaveType.video:
        if (fave.videoStudyAuthor == null) return null;
        return database.downloadVideoStream(
            videoId: fave.id, videoUserId: fave.videoStudyAuthor ?? "");
      case FaveType.study:
        if (fave.videoStudyAuthor == null) return null;
        return database.downloadStudyStream(
            studyId: fave.id, studyUserId: fave.videoStudyAuthor ?? "");
    }
  }
}
