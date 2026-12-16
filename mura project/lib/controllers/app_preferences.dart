import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _accountType = "";
  static const _isNewInstall = "new_install";
  static const _firstName = "first_name";
  static const _lastName = "last_name";
  static const _middleInitial = "middle_initial";
  static const _userId = "user_id";
  static const _title = "title";
  static const _avatar = "avatar";
  static const _basedInUS = "based_in_us";
  static const _basedInCity = "based_in_city";
  static const _basedInStateRegion = "based_in_state_region";
  static const _dateOfBirth = "date_of_birth";
  static const _gender = "gender";
  static const _pin = "pin";
  static const _isCertified = "is_certified";
  static const _isVerified = "is_verified";
  static const _seshTrackInfoOrder = "sesh_track_info_order";
  static const _homeProfileTrackInfoOrder = "home_profile_track_info_order";
  static const _programTrackInfoOrder = "program_track_info_order";
  static const _trackScreenInMetric = "track_screen_in_metric";
  static const _weight = "weight";
  static const _showSeshOgaMessage = "show_sesh_oga_message";
  static const _shownMotivatorInformationPopUp = "shown_motivator_information_pop_up";
  static const _fcmToken = "fcm_token";
  static const _shownProgramPollOptionsChoicesMessage =
      "shown_program_poll_options_choices_message";
  static const _profileRestrictionType = "profile_restriction_type";
  static const _profileRestrictionImposedBy = "profile_restriction_imposed_by";
  static const _isPrivate = "is_private";
  static const _isMaster = "is_master";
  static const _shownFirstProfileVideoUploadMessage = "shown_first_profile_video_upload_message";
  static const _shownFirstProfileStudyUploadMessage = "shown_first_profile_study_upload_message";
  static const _profileVideoFolderFilter = "profile_video_folder_filter";
  static const _profileVideoSortMode = "profile_video_sort_mode";
  static const _profileVideoLayoutType = "profile_video_layout_type";
  static const _profileStudyFolderFilter = "profile_study_folder_filter";
  static const _profileStudySortMode = "profile_study_sort_mode";
  static const _profileStudyLayoutType = "profile_study_layout_type";
  static const _pinUnlockState = "pin_unlocked";

  static setAccountType(String value) => setString(key: _accountType, value: value);
  static Future<String?> getAccountType() async => await getString(key: _accountType);

  static setFirstName(String value) => setString(key: _firstName, value: value);
  static Future<String?> getFirstName() async => await getString(key: _firstName);

  static setMiddleInitial(String value) => setString(key: _middleInitial, value: value);
  static Future<String?> getMiddleInitial() async => await getString(key: _middleInitial);

  static setLastName(String value) => setString(key: _lastName, value: value);
  static Future<String?> getLastName() async => await getString(key: _lastName);

  static setUserId(String value) => setString(key: _userId, value: value);
  static Future<String> getUserId() async => await getString(key: _userId) ?? "";

  static setTitle(String value) => setString(key: _title, value: value);
  static Future<String> getTitle() async => await getString(key: _title) ?? "";

  static setAvatar(String value) => setString(key: _avatar, value: value);
  static Future<String> getAvatar() async => await getString(key: _avatar) ?? "";

  static setDateOfBirth(DateTime value) => setString(key: _dateOfBirth, value: value.toString());
  static Future<String?> getDateOfBirth() async => await getString(key: _dateOfBirth);

  static setGender(String value) => setString(key: _gender, value: value);
  static Future<String?> getGender() async => await getString(key: _gender);

  static setBasedInUS(bool value) => setBool(key: _basedInUS, value: value);
  static Future<bool?> getBasedInUS() async => await getBool(key: _basedInUS);

  static setBasedInCity(String value) => setString(key: _basedInCity, value: value);
  static Future<String?> getBasedInCity() async => await getString(key: _basedInCity);

  static setBasedInStateRegion(String value) => setString(key: _basedInStateRegion, value: value);
  static Future<String?> getBasedInStateRegion() async => await getString(key: _basedInStateRegion);

  static setIsCertified(bool value) => setBool(key: _isCertified, value: value);
  static Future<bool?> getIsCertified() async => await getBool(key: _isCertified);

  static setIsVerified(bool value) => setBool(key: _isVerified, value: value);
  static Future<bool?> getIsVerified() async => await getBool(key: _isVerified);

  static setPin(String value) => setString(key: _pin, value: value);
  static Future<String?> getPin() async => await getString(key: _pin);

  static setPinUnlockedState(bool value) => setBool(key: _pinUnlockState, value: value);
  static Future<bool?> getPinUnlockedState() async => await getBool(key: _pinUnlockState);

  static setFCMtoken(String value) => setString(key: _fcmToken, value: value);
  static Future<String> getFCMtoken() async => await getString(key: _fcmToken) ?? "";

  static setSeshTrackInfoOrder(List<String> value) =>
      setStringList(key: _seshTrackInfoOrder, value: value);
  static Future<List<String>?> getSeshTrackInfoOrder() async =>
      await getStringList(key: _seshTrackInfoOrder);

  static setHomeProfileTrackInfoOrder(List<String> value) =>
      setStringList(key: _homeProfileTrackInfoOrder, value: value);
  static Future<List<String>?> getHomeProfileTrackInfoOrder() async =>
      await getStringList(key: _homeProfileTrackInfoOrder);

  static setProgramTrackInfoOrder(List<String> value) =>
      setStringList(key: _programTrackInfoOrder, value: value);
  static Future<List<String>?> getProgramTrackInfoOrder() async =>
      await getStringList(key: _programTrackInfoOrder);

  static noLongerNewInstall() => setBool(key: _isNewInstall, value: false);
  static Future<bool> isNewInstall() async => await getBool(key: _isNewInstall) ?? true;

  static setTrackScreenUnits(bool isMetric) => setBool(key: _trackScreenInMetric, value: isMetric);
  static Future<bool> getTrackScreenUnits() async =>
      await getBool(key: _trackScreenInMetric) ?? true;

  static setWeight(double value) => setDouble(key: _weight, value: value);
  static Future<double?> getWeight() async => await getDouble(key: _weight);

  static setShowSeshOgaMessage(bool hasShown) => setBool(key: _showSeshOgaMessage, value: hasShown);
  static Future<bool> getShowSeshOgaMessage() async =>
      await getBool(key: _showSeshOgaMessage) ?? false;

  static setShownMotivatorInformationPopUp(bool hasShown) =>
      setBool(key: _shownMotivatorInformationPopUp, value: hasShown);
  static Future<bool> getShownMotivatorInformationPopUp() async =>
      await getBool(key: _shownMotivatorInformationPopUp) ?? false;

  static setShownProgramPollOptionsChoicesMessage(bool hasShown) =>
      setBool(key: _shownProgramPollOptionsChoicesMessage, value: hasShown);
  static Future<bool> getShownProgramPollOptionsChoicesMessage() async =>
      await getBool(key: _shownProgramPollOptionsChoicesMessage) ?? false;

  static setProfileRestrictionImposedBy(String value) =>
      setString(key: _profileRestrictionImposedBy, value: value);
  static Future<String?> getProfileRestrictionImposedBy() async =>
      await getString(key: _profileRestrictionImposedBy);

  static setProfileRestrictionType(String value) =>
      setString(key: _profileRestrictionType, value: value);
  static Future<String?> getProfileRestrictionType() async =>
      await getString(key: _profileRestrictionType);

  static setIsPrivate(bool value) => setBool(key: _isPrivate, value: value);
  static Future<bool?> getIsPrivate() async => await getBool(key: _isPrivate);

  static setIsMaster(bool value) => setBool(key: _isMaster, value: value);
  static Future<bool?> getIsMaster() async => await getBool(key: _isMaster);

  static setShownFirstProfileVideoUploadMessage(bool hasShown) =>
      setBool(key: _shownFirstProfileVideoUploadMessage, value: hasShown);
  static Future<bool> getShownFirstProfileVideoUploadMessage() async =>
      await getBool(key: _shownFirstProfileVideoUploadMessage) ?? false;

  static setShownFirstProfileStudyUploadMessage(bool hasShown) =>
      setBool(key: _shownFirstProfileStudyUploadMessage, value: hasShown);
  static Future<bool> getShownFirstProfileStudyUploadMessage() async =>
      await getBool(key: _shownFirstProfileStudyUploadMessage) ?? false;

  static setProfileVideoFolderFilter(String value) =>
      setString(key: _profileVideoFolderFilter, value: value);
  static Future<String?> getProfileVideoFolderFilter() async =>
      await getString(key: _profileVideoFolderFilter);

  static setProfileVideoSortMode(String value) =>
      setString(key: _profileVideoSortMode, value: value);
  static Future<String?> getProfileVideoSortMode() async =>
      await getString(key: _profileVideoSortMode);

  static setProfileVideoLayoutType(String value) =>
      setString(key: _profileVideoLayoutType, value: value);
  static Future<String?> getProfileVideoLayoutType() async =>
      await getString(key: _profileVideoLayoutType);

  static setProfileStudyFolderFilter(String value) =>
      setString(key: _profileStudyFolderFilter, value: value);
  static Future<String?> getProfileStudyFolderFilter() async =>
      await getString(key: _profileStudyFolderFilter);

  static setProfileStudySortMode(String value) => setString(key: _profileStudySortMode, value: value);
  static Future<String?> getProfileStudySortMode() async =>
      await getString(key: _profileStudySortMode);

  static setProfileStudyLayoutType(String value) =>
      setString(key: _profileStudyLayoutType, value: value);
  static Future<String?> getProfileStudyLayoutType() async =>
      await getString(key: _profileStudyLayoutType);
  
  //----- Chat Methods -----
  static Future<void> setChatUnsendMessageContent(String chatId, String messageContent) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "chat_unsend_$chatId";
    prefs.setString(key, messageContent);
  }
  static Future<String?> getChatUnsendMessageContent(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "chat_unsend_$chatId";
    return prefs.getString(key);
  }
  static Future<void> removeChatUnsendMessageContent(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "chat_unsend_$chatId";
    prefs.remove(key);
  }

  //----- General Methods -----
  static setString({required String key, required String value}) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(key, value);
  }

  static Future<String?> getString({required String key}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static setStringList({required String key, required List<String> value}) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList(key, value);
  }

  static Future<List<String>?> getStringList({required String key}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key);
  }

  static setBool({required String key, required bool value}) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool(key, value);
  }

  static Future<bool?> getBool({required String key}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  static setInt({required String key, required int value}) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(key, value);
  }

  static Future<int?> getInt({required String key}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  static setDouble({required String key, required double value}) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble(key, value);
  }

  static Future<double?> getDouble({required String key}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

  static Future<bool> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.clear();
  }
}
