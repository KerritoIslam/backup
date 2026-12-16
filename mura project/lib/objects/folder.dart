import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

class Folder {
  Folder({
    required this.name,
    this.id
  }){
    id = id ?? TimeStamp.now().forID;
  }

  String name;
  String? id;

  factory Folder.fromMap(Map<String, dynamic> json) {
    return Folder(
      name: json[AppConstants.name] ?? "",
      id: json[AppConstants.id],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.name: name,
      AppConstants.id: id,
    };
  }
}