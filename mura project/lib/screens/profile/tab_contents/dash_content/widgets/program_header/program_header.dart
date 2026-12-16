import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/profile/tab_contents/dash_content/widgets/program_header/widgets/menu_button.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/filter_tag.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramHeader extends StatelessWidget {
  const ProgramHeader({
    super.key,
    required this.userInfo,
    required this.profileBelongsToUser,
    required this.filterSelectionNotifier,
    required this.database,
  });

  final UserInfo userInfo;
  final bool profileBelongsToUser;
  final Database database;
  final ValueNotifier filterSelectionNotifier;

  @override
  Widget build(BuildContext context) {
    return DatabaseWidget(
      databaseCall: database.getUserVisitedDocument(userInfo.userId),
      showLoading: false,
      pageGenerator: (rawdata) {
        List uservisitedsesh = rawdata[AppConstants.seshes] ?? [];
        List uservisitedprogram = rawdata[AppConstants.programs] ?? [];
        return DatabaseWidget(
          databaseCall: database.getUsersProgramsStream(progUserId: userInfo.userId),
          showLoading: false,
          isDownloadingCollection: true,
          pageGenerator: (programData) {
            List<Program> programsList = (programData[AppConstants.content] as List?)
                              ?.map((e) => Program.fromMap(e)).toList() ?? [];
            return DatabaseWidget(
              databaseCall: database.getUsersSeshesStream(seshUserId: userInfo.userId),
              isDownloadingCollection: true,
              showLoading: false,
              pageGenerator: (seshData) {
                List<Sesh> seshList = (seshData[AppConstants.content] as List?)
                              ?.map((e) => Sesh.fromMap(e)).toList() ?? [];
                return ValueListenableBuilder(
                  valueListenable: filterSelectionNotifier,
                  builder: (context, __, _) {
                    return SizedBox(
                      width: MediaQuery.of(context).size.width,
                      height: Dimensions.TABBAR_HEIGHT,
                      child: Row(
                        children: <Widget>[
                          if (profileBelongsToUser)
                            ProgramHeaderMenuButton(
                              userInfo: userInfo,
                              filter: filterSelectionNotifier.value,
                              seshList: seshList,
                              programsList: programsList,
                            ),
                          ...[AppLanguage.sesh, AppLanguage.programs].map((filter) =>
                              FilterTag(
                                  title: filter,
                                  badge: _getBedgeWidgetByFilter(filter, uservisitedsesh, seshList, uservisitedprogram, programsList),
                                  selected: filterSelectionNotifier.value == filter,
                                  hasNewContent: _visitedIsNotCurrent(
                                      filter == AppLanguage.sesh
                                          ? uservisitedsesh
                                          : uservisitedprogram,
                                      filter == AppLanguage.sesh
                                          ? seshList.map((e) => "${e.id}")
                                          : programsList.map((e) => "${e.id}")),
                                  onTap: () => _filterOnTap(filter, uservisitedsesh, seshList, uservisitedprogram, programsList)))
                        ],
                      ),
                    );
                  },
                );
              },
              downloadMethod: DownloadMethod.stream);
          },
          downloadMethod: DownloadMethod.stream);
      },      
    downloadMethod: DownloadMethod.stream);
  }

  void _filterOnTap(String filter, List visitedSesh, List currentSesh, List visitedProgram, List currentProgram) {
    final previousValue = filterSelectionNotifier.value;
    if (previousValue != filter) {
      if (previousValue == AppLanguage.sesh && _visitedIsNotCurrent(visitedSesh, currentSesh.map((e) => "${e.id}"))) {
        database.updateUserVisitedDocumentField(userInfo.userId, AppConstants.seshes, currentSesh.map((e) => e.id));
      } else if (previousValue == AppLanguage.programs && _visitedIsNotCurrent(visitedProgram, currentProgram.map((e) => "${e.id}"))) {
        database.updateUserVisitedDocumentField(userInfo.userId, AppConstants.programs, currentProgram.map((e) => e.id));
      }
      filterSelectionNotifier.value = filter;
    }
  }

  Widget _getBedgeWidgetByFilter(String filter, List visitedSesh, List currentSesh, List visitedProgram, List currentProgram) {
    String numberCount = "0";
    switch (filter) {
      case AppLanguage.programs:
        final newList =
            currentProgram.where((e) => !visitedProgram.contains(e.id));
        if (newList.isEmpty) {
          numberCount = currentProgram.length.toString();
        } else {
          numberCount = newList.length.toString();
        }
        break;
      case AppLanguage.sesh:
        final newList =
            currentSesh.where((element) => !visitedSesh.contains(element.id));
        if (newList.isEmpty) {
          numberCount = currentSesh.length.toString();
        } else {
          numberCount = newList.length.toString();
        }
        break;
      default:
        break;
    }
    return TextDisplay(
      text: numberCount,
      fontColor: FontColor.white,
      fontSize: FontSize.mainTabTitle,
      fontWeight: FontWeight.bold,
    );
  }

  bool _visitedIsNotCurrent(Iterable previous, Iterable current) =>
      current.any((ec) => !previous.contains(ec));
}
