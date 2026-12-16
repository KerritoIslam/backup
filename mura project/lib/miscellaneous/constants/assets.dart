import 'package:mura/controllers/firebase/user_authentication.dart';

class Assets {
  static const base = "assets/";
  static const backgrounds = "${base}backgrounds/";
  static const logos = "${base}logos/";
  static const icons = "${base}icons/";
  static const sounds = "${base}sounds/";

  static const app_background = "${backgrounds}app_background.png";
  static String signin_background = "${backgrounds}signin_background.png";
  static String appbar_background = "${backgrounds}appbar_background.png";
  static String dropdown_background = "${backgrounds}dropdown_background.png";
  static String home_background = "${backgrounds}home_background.png";
  static String sesh_program_chat_background = "${backgrounds}sesh_program_chat_background.png";
  static String default_map = "${backgrounds}default_map.png";
  static String street_map = "${backgrounds}street_map.png";
  static String dark_map = "${backgrounds}dark_map.png";

  static String muralogo_word = "${logos}muralogo_word.png";
  static String muralogo_transparent = "${logos}mura_transparent.png";
  static String muralogo_vertical_and_ios = "${logos}vertical_mura_and_ios.png";
  static String seek_logo = logos + "home_seek.png";
  static String home_village = "${logos}home_village_logo.png";
  static String home_track = "${logos}home_track_logo.png";
  static String home_profile = "${logos}home_profile_logo.png";
  static String home_pchat = "${logos}home_pchat_logo.png";
  
  static String active_left_arrow = "${icons}left_active arrow.png";
  static String active_right_arrow = "${icons}right_active arrow.png";
  static String inactive_left_arrow = "${icons}left_Inactive arrow.png";
  static String inactive_right_arrow = "${icons}right_Inactive arrow.png";
  static String add = "${icons}add.png";
  static String ladies = "${icons}ladies.png";
  static String fellas = "${icons}fellas.png";
  static String hut = "${icons}hut.png";
  static String broadcast_selected = "${icons}broadcast_selected.png";
  static String broadcast_unselected = "${icons}broadcast_unselected.png";
  static String home_profile_icon = icons + "home_profile_icon.png";
  // static String certified_business = icons + "certified_business.png";
  // static String certified_expert = icons + "certified_expert.png";
  static const String add_believers = "${icons}add_believer.png";
  static const String believer_added = "${icons}believer_added.png";
  static const String believers_blocked = "${icons}believers_blocked.png";
  static const String add_motivators = "${icons}add_motivator.png";
  static const String motivator_added = "${icons}motivator_added.png";
  static const String motivators_blocked = "${icons}motivators_blocked.png";
  // static String certified_trainer = icons + "certified_trainer.png";
  static String checklist = "${icons}checklist.png";
  static String dispute = "${icons}dispute.png";
  static String expert = "${icons}expert.png";
  static String pchat = "${icons}pchat.png";
  static String flex_selected = "${icons}flex_selected.png";
  static String flex_unselected = "${icons}flex_unselected.png";
  static String filter = "${icons}filter_icon.png";
  static String health_card = "${icons}health_card.png";
  static String high_intensity = "${icons}high_intensity.png";
  static String info = "${icons}info.png";
  static const String lean_negative = "${icons}lean_negative.png";
  static const String lean_positive = "${icons}lean_positive.png";
  static String low_Intensity = "${icons}low_Intensity.png";
  static String mid_intensity = "${icons}mid_intensity.png";
  static String lh_intensity = "${icons}lh_intensity.png";
  static String lm_intensity = "${icons}lm_intensity.png";
  static String lmh_intensity = "${icons}lmh_intensity.png";
  static String mh_intensity = "${icons}mh_intensity.png";
  static const String negative = "${icons}negative.png";
  static const String neutral = "${icons}neutral.png";
  static const String new_message = "${icons}new_message.png";
  static const String positive = "${icons}positive.png";
  static const String location = icons + "location.png";
  static String poll = "${icons}poll.png";
  static String verified_business = "${icons}verified_business.png";
  static String verified_expert = "${icons}verified_expert.png";
  static String verified_trainer = "${icons}verified_trainer.png";
  static String verified_business_white = "${icons}verified_business_white.png";
  static String verified_expert_white = "${icons}verified_expert_white.png";
  static String verified_trainer_white = "${icons}verified_trainer_white.png";
  static String home_settings = "${icons}home_settings_icon.png";
  static String village = "${icons}village.png";
  static String weather_blue_cloud = "${icons}weather_blue_cloud.png";
  static String weather_dark_cloud = "${icons}weather_dark_cloud.png";
  static String weather_night = "${icons}weather_night.png";
  static String weather_rainy = "${icons}weather_rainy.png";
  static String weather_snowy = "${icons}weather_snowy.png";
  static String weather_sunny_cloud = "${icons}weather_sunny_cloud.png";
  static String weather_sunny = "${icons}weather_sunny.png";
  static String weather_thunder = "${icons}weather_thunder.png";
  static String study_upcoming = "${icons}study_upcoming.png";
  static String lock = "${icons}lock.png";
  static String video_upcoming = "${icons}video_upcoming.png";
  static String vaudeo = "${icons}audeo.png";
  static String pchat_blue = "${icons}pchat_blue.png";
  static String goal = "${icons}goal.png";
  static String sponsor = "${icons}sponsor.png";
  static String helpful_unselected = "${icons}helpful_unselected.png";
  static String helpful_selected = "${icons}helpful_selected.png";
  static String unhelpful_unselected = "${icons}unhelpful_unselected.png";
  static String unhelpful_selected = "${icons}unhelpful_selected.png";
  static String study_color_icon = "${icons}study_color_icon.png";

  static const String navigationArrow = '${icons}nav_arrow_map.png';
  static const String destinationMarker = '${icons}destination_marker.png';
  static const String randomisationIcon = '${icons}randomise.png';

  static const String receiverRingTone = '${sounds}receiver_ringtone.mp3';
  static const String callerRingTone = '${sounds}caller_ringtone.mp3';


  static String getVerifiedIcon(UserType userType) {
    switch (userType) {
      case UserType.business:
        return verified_business;
      case UserType.expert:
        return verified_expert;
      case UserType.trainer:
        return verified_trainer;
      default:
        return "";
    }
  }

  // static String getCertifiedIcon(UserType userType){
  //   switch(userType){
  //     case UserType.business:
  //       return certified_business;
  //     case UserType.expert:
  //       return certified_expert;
  //     case UserType.trainer:
  //       return certified_trainer;
  //     default:
  //       return "";
  //   }
  // }
}
