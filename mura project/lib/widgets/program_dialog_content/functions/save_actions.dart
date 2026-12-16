import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/utils/object_comparer.dart';

Future setLocationIfVirtualOnly(Program currProg, String authorId) async {
  if (currProg.isOnlyVirtual){
    final authorSnapshot = await Database(userId: authorId).downloadUserInfo(userId: authorId);
    final authorInfo = UserInfo.fromSnapshot(authorSnapshot);
    currProg.location = authorInfo.basedInPosition;
  }
}

String? onlyVirtualStatusChanged;

void writeChangesToChat(Database database, Program currProg, Program origProg) {
      ObjectComparer comparer = ObjectComparer(oldObject: origProg.toMap(), newObject: currProg.toMap());
      List<String> changedProperties = comparer.getChangedProperties();
      if (changedProperties.contains(AppConstants.isOnlyVirtual)){
        if(currProg.isOnlyVirtual) {
          onlyVirtualStatusChanged = AppLanguage.programIsOnlyVirtual;
        } else {
          onlyVirtualStatusChanged = AppLanguage.locationIsSetForProgram;
        }
        changedProperties.removeWhere((e) => e == AppConstants.isOnlyVirtual);
        changedProperties.removeWhere((e) => e == AppConstants.location);
      }
      _uploadChangedPropertiesToChat(database, currProg, changedProperties);
      _uploadChangedPropertiesToChat(database, currProg, changedProperties);
  }

void _uploadChangedPropertiesToChat(Database database, Program currProg, List<String> changedProperties) {
  _makeChangedPropertiesMoreReadable(changedProperties);
  if(onlyVirtualStatusChanged != null){
    changedProperties.add(onlyVirtualStatusChanged!);
  }
  for (String field in changedProperties.toSet()) {
    ChatMessage message = ChatMessage(
      author: currProg.author,
      content: AppLanguage.fieldHasBeenUpdated(field),
      datetime: TimeStamp.now(),
      isInformationLine: true,
    );
    database.uploadSeshProgramChatMessage(
      chatId: currProg.chatId!,
      message: message.toMap(),
      onDone: (docId) {
        message.id = docId;
      });
  }
}

void _makeChangedPropertiesMoreReadable(List<String> changedProperties) {
  for (int i = 0; i < changedProperties.length; i++) {
    String currProp = changedProperties[i];
    if (_propertyKeySubstitutionMap.containsKey(currProp)) {
      changedProperties[i] = _propertyKeySubstitutionMap[currProp]!;
    }
    changedProperties[i] = changedProperties[i].capitalized;
  }
}

Map<String, String> _propertyKeySubstitutionMap = {
  AppConstants.finalRate: AppLanguage.rate,
  AppConstants.frequency: AppLanguage.frequency,
  AppConstants.highIntensity: AppLanguage.intensity,
  AppConstants.midIntensity: AppLanguage.intensity,
  AppConstants.lowIntensity: AppLanguage.intensity,
  AppConstants.linkedStudyPosts: AppLanguage.linkedStudyPosts,
  AppConstants.occurrences: AppLanguage.schedule,
  AppConstants.location: AppLanguage.location,
  AppConstants.isVirtual : AppLanguage.mode,
  AppConstants.inPerson : AppLanguage.mode,
  AppConstants.inGym : AppLanguage.mode,
  AppConstants.inPool : AppLanguage.mode,
  AppConstants.inStudio : AppLanguage.mode,
  AppConstants.isOutdoors : AppLanguage.mode,
  AppConstants.isOnField : AppLanguage.mode,
  AppConstants.isIndoors : AppLanguage.mode,
  AppConstants.homeVisit : AppLanguage.mode,
  AppConstants.onCourt : AppLanguage.mode,
  AppConstants.finalRate : AppLanguage.rate,
  AppConstants.originalRate : AppLanguage.rate,
};
