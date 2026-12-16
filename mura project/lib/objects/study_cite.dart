import 'package:mura/miscellaneous/constants/app_constants.dart';

class StudyCite {
  StudyCite({
    required this.selection,
    required this.studyId,
    required this.studyAuthor
  });

  List<int> selection;
  String studyId;
  String studyAuthor;
  String? authorShowName;

  factory StudyCite.fromMap(Map<String, dynamic> json) {
    List selectionList = json[AppConstants.selection] ?? [];
    return StudyCite(
      selection: selectionList.map((e) => e as int).toList(),
      studyId: json[AppConstants.studyId],
      studyAuthor: json[AppConstants.studyAuthor]
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.selection: selection,
      AppConstants.studyId: studyId,
      AppConstants.studyAuthor: studyAuthor
    };
  }
}