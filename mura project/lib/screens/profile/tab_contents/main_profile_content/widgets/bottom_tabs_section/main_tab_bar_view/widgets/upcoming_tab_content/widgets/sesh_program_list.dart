import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/pagination.dart';
import 'package:mura/controllers/location_methods.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/program/program_view.dart';
import 'package:mura/widgets/sesh/sesh_view.dart';
import 'package:geolocator/geolocator.dart';

import 'upcoming_tab_empty_list.dart';

class UpcomingSeshProgramList extends StatefulWidget {
  const UpcomingSeshProgramList({
    super.key,
    required this.seshprogramIds,
    required this.isSesh,
    required this.userInfo,
    this.scrollController, 
  });
  final List<String> seshprogramIds;
  final bool isSesh;
  final UserInfo userInfo;
  final ScrollController? scrollController;

  @override
  State<UpcomingSeshProgramList> createState() => _UpcomingSeshProgramListState();
}

class _UpcomingSeshProgramListState extends State<UpcomingSeshProgramList> {
  late final PaginationService paginationService;
  late Database database;
  Position? currentPosition;

  @override
  void initState() {
    database = Database(userId: widget.userInfo.userId);
    _getCurrentPosition();
    paginationService = PaginationService(
      query: widget.isSesh 
          ? database.getSeshes((collection) => collection
              .where(AppConstants.participantIds, arrayContains: widget.userInfo.userId)
              .orderBy(AppConstants.nextOccurrenceDateTime, descending: true))
          : database.getPrograms((collection) => collection
              .where(AppConstants.participantIds, arrayContains: widget.userInfo.userId)
              .orderBy(AppConstants.nextOccurrenceDateTime, descending: true)),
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
      emptyListWidget: widget.isSesh 
          ? UpcomingTabEmptyList(text: AppLanguage.noUpcomingSesh)
          : UpcomingTabEmptyList(text: AppLanguage.noUpcomingProgram),
      itemBuilder: (data, index, _) {
        if (widget.isSesh) {
          Sesh currSesh = Sesh.fromMap(data);
          if (currentPosition != null) currSesh.setDistance(currentPosition!);
          if (currSesh.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true) {
            currSesh.nextOccurenceDateTime = currSesh.calenderStartTime;

            if (!(currSesh.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true)) {
              database.updateSesh(currSesh.id ?? "", currSesh.toMap());
            }
          }
          return SeshView(
            sesh: currSesh,
            profileView: true,
            checklist: widget.userInfo.checklist!,
          );
        } else {
          Program currProgram = Program.fromMap(data);
          if (currentPosition != null) currProgram.setDistance(currentPosition!);
          if (currProgram.isGroup ?? false) {
            if (currProgram.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true) {
              currProgram.nextOccurenceDateTime = currProgram.nextOccurrenceStartTime();

              if (!(currProgram.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true)) {
                database.updateProgram(currProgram.id ?? "", currProgram.toMap());
              }
            }
          } else if (currProgram.isPlanSentToClient || !currProgram.isPlanDeclined) {
            if (currProgram.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true) {
              currProgram.nextOccurenceDateTime = currProgram.nextOccurrenceStartTime();

              if (!(currProgram.nextOccurenceDateTime?.add(Duration(minutes: 25)).hasPassed ?? true)) {
                database.updateProgram(currProgram.id ?? "", currProgram.toMap());
              }
            }
          }
          return ProgramView(
            program: currProgram,
            userInfo: widget.userInfo,
            profileView: true,
            checklist: widget.userInfo.checklist!,
          );
        }
      },
    );
  }

  void _getCurrentPosition() => LocationMethods
        .currentPosition(context).then((value) => setState(() {
            currentPosition = value;
        }));
}
