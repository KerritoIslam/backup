import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/study_cite.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/add_study_dialog/add_study_dialog.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/pages.dart';

/// Pop up dialog to allow users to select studys they would like to cite
void citeStudysDialog(
  BuildContext context, {
  required Function(List<StudyPost>) onCiteSubmit,
  required StudyPost post,
  required List<StudyPost> allUserStudys,
  required List<StudyPost> userFavedStudys,
  required List<int> textSelection,
  required UserModel userModel,
  required bool isPrimaryTab
}) async { 
  // Any studys in cites that have an index in the selected text
  List<String> selectedStudys = [];
  for (StudyCite cite in isPrimaryTab ? post.mainTabContentCites! : post.secondaryTabParagraphCites!) {
    if (cite.selection.any((index) => textSelection.contains(index))) {
      selectedStudys.add(cite.studyId);
    }
  }

  await getUnfavedStudys(context, post, allUserStudys, userFavedStudys, isPrimaryTab)
  .then((unFavedStudysList) {

    // Remove faved studys that were authored by current user so they don't appear twice
    userFavedStudys.removeWhere((fave) => allUserStudys.map((e) => e.id).contains(fave.id));

    AppDialog.glassDialog(
      context, 
      roundTop: false,
      roundBottom: false,
      height: DialogPopUpHeight.large,
      content: BasePage(
        hasAppBar: false,
        child: AddStudysDialog(
          selectedAllStudys: allUserStudys.where((e) => selectedStudys.contains(e.id)).toList(),
          allUserStudys: allUserStudys,
          selectedFavedStudys: userFavedStudys.where((e) => selectedStudys.contains(e.id)).toList() + unFavedStudysList,
          userFavedStudys: userFavedStudys + unFavedStudysList,
          onSubmit: (List<StudyPost> studyList) {
            // Cleanup to delete any cites that reference now deleted studys
            List<StudyCite> deletedStudyCites = (isPrimaryTab ? post.mainTabContentCites! : post.secondaryTabParagraphCites!)
              .where((cite) => !allUserStudys.any((study) => study.id == cite.studyId)
              && !userFavedStudys.any((study) => study.id == cite.studyId)
              && cite.studyAuthor == userModel.userId
              ).toList();
            studyList.removeWhere((post) => deletedStudyCites.map((e) => e.studyId).contains(post.id));
            onCiteSubmit(studyList);
          }
        )
      )
    );
  });
}

/// Retrieve a list of all studys that were cited but have since been unfaved
Future<List<StudyPost>> getUnfavedStudys(
  BuildContext context,
  StudyPost post,
  List<StudyPost> allUserStudys,
  List<StudyPost> userFavedStudys,
  bool isPrimaryTab
) async {
  // If the cite is not in user studys or faved studys, it was unFaved and needs to be retrieved
  List<StudyCite> unFavedCites = isPrimaryTab ? post.mainTabContentCites! : post.secondaryTabParagraphCites!.where((cite) => 
    !allUserStudys.any((study) => study.id == cite.studyId) && !userFavedStudys.any((study) => study.id == cite.studyId)
    ).toList();
  Map<String, List<String>> unfavedCitesMap = {};
  for (StudyCite cite in unFavedCites) {
    if (unfavedCitesMap.keys.contains(cite.studyAuthor)) {
      unfavedCitesMap[cite.studyAuthor]!.add(cite.studyId);
    } else {
      unfavedCitesMap[cite.studyAuthor] = [cite.studyId];
    }
  }
  Database database = Database(userId: "");
  Map<String, Map<String, dynamic>> unfavedStudysMapFuture = 
    await database.downloadListOfStudys(studyIds: unfavedCitesMap);
  List<StudyPost> unFavedStudysList = [];
  for (MapEntry entry in unfavedStudysMapFuture.entries) {
    StudyPost post = StudyPost.fromMap(entry.value);
    post.id = entry.key;
    unFavedStudysList.add(post);
  }
  return unFavedStudysList;
}