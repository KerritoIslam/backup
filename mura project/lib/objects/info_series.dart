import '../miscellaneous/constants/app_constants.dart';

class InfoSeries {
  bool? profile;
  bool? calendar;
  bool? motivators;
  bool? dash;
  bool? study;
  bool? video;
  bool? eval;
  bool? home;
  bool? track;
  bool? pchat;
  bool? village;
  bool? settings;
  bool? account;
  bool? sesh;
  bool? program;
  bool? seshChat;
  bool? seshTrack;
  bool? programChat;
  bool? programTrack;

  InfoSeries(
      {this.profile,
      this.calendar,
      this.motivators,
      this.dash,
      this.study,
      this.video,
      this.eval,
      this.home,
      this.track,
      this.pchat,
      this.village,
      this.settings,
      this.account,
      this.sesh,
      this.program,
      this.seshChat,
      this.seshTrack,
      this.programChat,
      this.programTrack});

  factory InfoSeries.fromMap(Map<String, dynamic> json, {String userId = ""}) {
    return InfoSeries(
        profile: json[AppConstants.profile] ?? false,
        calendar: json[AppConstants.calendar] ?? false,
        motivators: json[AppConstants.motivators] ?? false,
        dash: json[AppConstants.dash] ?? false,
        study: json[AppConstants.study] ?? false,
        video: json[AppConstants.video] ?? false,
        eval: json[AppConstants.eval] ?? false,
        home: json[AppConstants.home] ?? false,
        pchat: json[AppConstants.pchat] ?? false,
        village: json[AppConstants.village] ?? false,
        settings: json[AppConstants.settings] ?? false,
        account: json[AppConstants.account] ?? false,
        sesh: json[AppConstants.sesh] ?? false,
        program: json[AppConstants.program] ?? false,
        seshChat: json[AppConstants.seshchat] ?? false,
        seshTrack: json[AppConstants.seshTrack] ?? false,
        programChat: json[AppConstants.programChat] ?? false,
        programTrack: json[AppConstants.programTrack] ?? false,
        track: json[AppConstants.track] ?? false);
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.profile: profile,
      AppConstants.calendar: calendar,
      AppConstants.motivators: motivators,
      AppConstants.dash: dash,
      AppConstants.study: study,
      AppConstants.video: video,
      AppConstants.eval: eval,
      AppConstants.home: home,
      AppConstants.pchat: pchat,
      AppConstants.village: village,
      AppConstants.settings: settings,
      AppConstants.account: account,
      AppConstants.sesh: sesh,
      AppConstants.program: program,
      AppConstants.seshchat: seshChat,
      AppConstants.seshTrack: seshTrack,
      AppConstants.programChat: programChat,
      AppConstants.programTrack: programTrack,
      AppConstants.track: track
    };
  }
}
