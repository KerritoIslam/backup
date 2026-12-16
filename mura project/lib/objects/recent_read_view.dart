import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

class RecentReadView {
  RecentReadView({
    required this.datetime,
    required this.id,
  });

  DateTime datetime;
  String id;

  factory RecentReadView.fromMap(Map<String, dynamic> json) {
    // List selectionList = json[AppConstants.selection] ?? [];
    return RecentReadView(
      datetime: (json[AppConstants.dateTime] as Timestamp).toDate(),
      id: json[AppConstants.id],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.dateTime: datetime,
      AppConstants.id: id,
    };
  }
}
