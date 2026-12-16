import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/models/checklist_model.dart';
import 'package:mura/objects/user_info.dart';

import '../../../controllers/firebase/database.dart';
import '../../../miscellaneous/constants/app_constants.dart';
import '../../../objects/goal.dart';

loadChecklistModelData({required Database database, required String userId, required ChecklistModel checklistModel}) {
    database.downloadUserInfo(userId: userId).then((userInfoSnap) {
      if (userInfoSnap.data() != null) {
        UserInfo userInfo = UserInfo.fromSnapshot(userInfoSnap);
        checklistModel.processUserInfo(userInfo);
      }
      database.downloadUserGoals(userId: userId).then((userGoalsSnap) {
        Map<String, dynamic> usergoal = DatabaseCleaningMethods.purifyDatabaseSnapshot(userGoalsSnap);
        if (usergoal.isNotEmpty) {
          List userGoals = usergoal[AppConstants.goals].map((e) => Goal.fromMap(e)).toList();
          checklistModel.processUserGoals(userGoals);
        }
      });
    });
}