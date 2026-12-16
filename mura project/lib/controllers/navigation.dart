import 'package:flutter/material.dart';
import 'package:mura/objects/invitable_group.dart';
import 'package:mura/models/call_model.dart';
import 'package:mura/objects/pad_notes.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/bottom_tabs_section/main_tab_bar_view/widgets/pad_tab_content/widget/pad_screen.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_published_view/widgets/blog_post_published_sliver_view.dart';
import 'package:mura/screens/village/widgets/village_card/village_card_main_content/village_post_fsp.dart';
import 'package:mura/screens/address_finder/pages/main_address_finder.dart';
import 'package:mura/screens/settings/pages/help.dart';
import 'package:mura/screens/settings/pages/privacy.dart';
import 'package:mura/screens/settings/pages/widgets/account/profile_information.dart';
import 'package:mura/screens/settings/pages/widgets/alerts/alerts_settings.dart';
import 'package:mura/screens/settings/pages/widgets/purse/purse.dart';
import 'package:mura/screens/settings/pages/widgets/limit_villagers/limit_villagers.dart';
import 'package:mura/utils/wrappers/offline_builder_wrapper.dart';
import 'package:mura/screens/vaudeo/screens/pickup/pickup_layout.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/screens/home/home.dart';
import 'package:mura/screens/profile/tab_contents/video_study_content/widgets/study_views/study_post_edit_view/study_post_edit_view.dart';
import 'package:mura/screens/profile/user_profile.dart';
import 'package:mura/screens/settings/pages/account.dart';
import 'package:mura/screens/settings/settings.dart';
import 'package:mura/screens/sign_up/main_signup.dart';
import 'package:mura/screens/track/pages/bcast_page.dart';
import 'package:mura/screens/track/pages/main_track/main_track_page.dart';
import 'package:mura/screens/vaudeo/screens/video_call_screen.dart';
import 'package:mura/screens/vaudeo/screens/voice_call_screen.dart';
import 'package:mura/widgets/chat/chat_screen.dart';
import 'package:mura/widgets/full_screen_message_dialog.dart';
import 'package:mura/widgets/chat/main_page_content/widgets/invite/screens/group_edit_screen.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/web_view.dart';
import '../screens/village/village.dart';
import '../screens/pchat/main_pchat/main_pchat.dart';
import '../screens/program_screens/program_screens.dart';
import '../screens/seek/seek.dart';
import '../screens/sesh_screens/sesh_screens.dart';
import '../screens/sign_in/main_signin.dart';
import '../screens/sign_in/pin_login.dart';
import 'firebase/user_authentication.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/widgets/health_card/full_screen_health_card.dart';
import 'package:mura/objects/participant.dart';

class Navigation {
  static goToProgramScreens(BuildContext context,
      {bool replaceCurrent = false,
      bool makeFirst = false,
      required Program program,
      DateTime? lastOpened,
      Position? currentPosition,
      VoidCallback? onReturnPop,
      Function()? showPopUpOnEnter}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
      resizeToAvoidBottomInset: false,
      scaffold: ProgramScreens(
          currentPosition: currentPosition,
          program: program,
          lastOpened: lastOpened,
          onReturnPop: onReturnPop,
          showPopUpOnEnter: showPopUpOnEnter),
    ));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToSeshScreens(
      BuildContext context, {
        bool replaceCurrent = false,
        bool makeFirst = false,
        DateTime? lastOpened,
        Position? currentPosition,
        required Sesh sesh,
        Function()? showPopUpOnEnter,
      }) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
          resizeToAvoidBottomInset: false,
          scaffold: SeshScreens(
              currentPosition: currentPosition,
              sesh: sesh,
              showPopUpOnEnter: showPopUpOnEnter,
              lastOpened: lastOpened
          ),
        ));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToVideoCallScreen(
      BuildContext context, {
        bool replaceCurrent = false,
        bool makeFirst = false,
        required Call call,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: VideoCallScreen(call: call));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToAudioCallScreen(
      BuildContext context, {
        bool replaceCurrent = false,
        bool makeFirst = false,
        required Call call,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: VoiceCallScreen(call: call));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst,
        transparent: true);
  }

  static goToGroupEditScreens(
      BuildContext context, {
        required InviteGroup group,
        required UserInfo currentUserInfo,
        required bool isSesh,
        required List<String> expelled,
        required Function() requestStatusCallBack,
        bool replaceCurrent = false,
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(
        fallback: GroupEditScreen(
          currentUserInfo: currentUserInfo,
          group: group,
          isSesh: isSesh,
          expelled: expelled,
          refreshStatusCallback: requestStatusCallBack,
        ));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst,
        transparent: true,
        transitionsBuilder: _rightToLeftSlideInTransition);
  }

  static Widget _rightToLeftSlideInTransition(context, animation, secondaryAnimation, child) {
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    const curve = Curves.ease;

    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

    return SlideTransition(
      position: animation.drive(tween),
      child: child,
    );
  }

  static goToFullScreenHealthCard(
    BuildContext context, {
      bool replaceCurrent = false,
      bool makeFirst = false,
      required isUserInProgramLocation,
      required showConversionRateTerms,
      Map<String, dynamic>? programAuthorLocation,
      required String healthCardUserId,
      required Program? program,
      Function(Participant newParticipant)? onSubmit,
      bool alreadyInProgram = false,
      required String priceText
    }
  ) {
    CrossRoad crossRoad = CrossRoad(
      fallback: FullScreenHealthCardContent(
        isUserInProgramLocation: isUserInProgramLocation,
        showConversionRateTerms: showConversionRateTerms,
        programAuthorLocation: programAuthorLocation,
        healthCardUserId: healthCardUserId,
        program: program,
        onSubmit: onSubmit,
        alreadyInProgram: alreadyInProgram,
        priceText: priceText
      )
    );
    goToPage(
      context,
      crossRoad: crossRoad,
      replaceCurrent: replaceCurrent,
      makeFirst: makeFirst,
      transparent: true
    );
  }

  static goToFullScreenPU(
      BuildContext context, {
        bool replaceCurrent = false,
        bool makeFirst = false,
        required String header,
        required String bodyText,
        required String buttonText,
        FontColor? bodyFontColor,
        FontWeight? bodyFontWeight,
        Function()? onButtonTap,
        RichText? richText,
      }) {
    CrossRoad crossRoad = CrossRoad(
        fallback: FullScreenMessagePU(
          header: header,
          bodyText: bodyText,
          buttonText: buttonText,
          onButtonTap: onButtonTap,
          bodyFontcolor: bodyFontColor,
          bodyFontWeight: bodyFontWeight,
          richText: richText,
        )
    );
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst,
        transparent: true
    );
  }

    static goToFullScreenPUWidget(
      BuildContext context, {
        bool replaceCurrent = false,
        bool makeFirst = false,
        required String header,
        FontColor? bodyFontColor,
        FontWeight? bodyFontWeight,
        Function()? onButtonTap,
        required Widget widget
      }) {
    CrossRoad crossRoad = CrossRoad(
        fallback: FullScreenWidgetPU(
          header: header,
          onButtonTap: onButtonTap,
          bodyFontcolor: bodyFontColor,
          bodyFontWeight: bodyFontWeight,
          widget: widget,
        )
    );
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst,
        transparent: true
    );
  }

  static goToWebView(BuildContext context,
      {required String url,bool replaceCurrent = false, bool makeFirst = false}) {
    CrossRoad crossRoad = CrossRoad(fallback: VaudeoPickupLayout(
        scaffold: WebView(url: url,)));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToSignIn(BuildContext context, {bool replaceCurrent = false, bool makeFirst = false}) {
    CrossRoad crossRoad = CrossRoad(fallback: MainSignIn());
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToSignUp(BuildContext context, {bool replaceCurrent = false, bool makeFirst = false}) {
    CrossRoad crossRoad = CrossRoad(fallback: MainSignUp());
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goHome(BuildContext context, String userid, {bool replaceCurrent = false, bool makeFirst = false, bool isSignUp = false,bool isNotification = false}) {
    CrossRoad crossRoad = CrossRoad(fallback: HomePage(isNotification: isNotification,userId: userid, isSignUp: isSignUp));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst, isSignUp: isSignUp);
  }

  static goToPinLogin(BuildContext context, String userid, {void Function()? onPinSucess, required String userPin, bool replaceCurrent = false, bool makeFirst = false}) {
    CrossRoad crossRoad = CrossRoad(fallback: PinLogin(userPinEncrypted: userPin, userid: userid, onPinSucess: onPinSucess));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToSettings(BuildContext context, {bool replaceCurrent = false, bool makeFirst = false}) {
    CrossRoad crossRoad = CrossRoad(fallback: VaudeoPickupLayout(scaffold: Settings()));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToAccountPage(BuildContext context, {
    required UserInfo currentUserInfo,
    bool replaceCurrent = false,
    bool makeFirst = false,
  }) {
    CrossRoad crossRoad = CrossRoad(fallback: Account(userInfo: currentUserInfo));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToLimitVillagersPage(BuildContext context, { 
        required UserInfo currentUserInfo,
        bool replaceCurrent = false, 
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: LimitVillaggers(userInfo: currentUserInfo));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToPrivacyPage(BuildContext context, { 
        required UserInfo userInfo,
        bool replaceCurrent = false, 
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: PrivacyPage(userInfo: userInfo,));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToProfileInformation(BuildContext context, {
        required UserInfo currentUserInfo,
        bool replaceCurrent = false, 
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: ProfileInformation(userInfo: currentUserInfo));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToPurseProfile(BuildContext context, {
        required UserInfo currentUserInfo,
        bool replaceCurrent = false, 
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: PurseProfile(userInfo: currentUserInfo));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToAlertsSettings(BuildContext context, {
        required UserInfo currentUserInfo,
        bool replaceCurrent = false, 
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: AlertSettings(userInfo: currentUserInfo));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToHelpPage(BuildContext context, { 
        bool replaceCurrent = false, 
        bool makeFirst = false,
      }) {
    CrossRoad crossRoad = CrossRoad(fallback: HelpPage());
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToAddressFinder(BuildContext context,
      {required bool isSesh,
        required dynamic seshProgram,
        required Function(String value) onSubmit,
        required Function(dynamic seshProgram) onChanged,
        Function()? clearLocation,
        bool isBasicInfo = false,
        bool replaceCurrent = false,
        bool makeFirst = false}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
            resizeToAvoidBottomInset: false,
            scaffold:
            MainAddressFinder(isSesh: isSesh,onChanged: onChanged,seshProgram: seshProgram,onSubmit:onSubmit,clearLocation: clearLocation,isBasicInfo: isBasicInfo,)));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToTrack(BuildContext context,
      {required String userId,
        bool replaceCurrent = false,
        bool makeFirst = false,
        required String previousPage}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(scaffold: MainTrackPage(userId: userId, previousPage: previousPage, pageController: PageController(),)));
    goToPage(context,
        crossRoad: crossRoad,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static goToTrackBcastPost(BuildContext context,
      {bool replaceCurrent = false,
        bool makeFirst = false,
        required bool photo,
        required Function onPost}) {
    CrossRoad crossRoad =
    CrossRoad(fallback: VaudeoPickupLayout(scaffold: BcastPage(photo: photo, onPost: onPost)));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToPchat(BuildContext context,
      {required String userId, bool replaceCurrent = false, bool makeFirst = false}) {
    CrossRoad crossRoad =
    CrossRoad(fallback: VaudeoPickupLayout(scaffold: MainPchat(userId: userId)));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToVillage(BuildContext context,
      {required String userId,
        bool replaceCurrent = false,
        bool makeFirst = false,
        int? initialIndex}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(scaffold: Village(userId: userId, initialIndex: initialIndex)));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToVillagePostFSP(BuildContext context,
      {required String postId,
        required String userId,
        bool showReplySpu = false,
        String? responseId}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VillagePostFSP(
            postId: postId,
            isNavigation: true,
            userId: userId,
            showReplySpu: showReplySpu,
            responseId: responseId));
    goToPage(context, crossRoad: crossRoad, transparent: true);
  }

  static goToSeek(BuildContext context,
      {bool replaceCurrent = false,
        bool makeFirst = false,
        String? seshId,
        String? programId,
        String? prefillSearch}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
            scaffold: Seek(
              programId: programId,
              seshId: seshId,
              prefillSearch: prefillSearch,
            )));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static openChat(
      BuildContext context, {
        required String chatId,
        DateTime? lastOpened,
        bool replaceCurrent = false,
        bool makeFirst = false,
        bool isMuraChat = false,
      }) {
    final
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
            scaffold: ChatScreen(chatId: chatId, isMuraChat: isMuraChat, lastOpened: lastOpened)));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static openProfile(BuildContext context,
      {required String userId,
      bool replaceCurrent = false,
      bool makeFirst = false,
      bool isDashPU = false,
      bool? showBack,
      int? startPageIndex,
      int? initialIndex,
      String? programId,
      String? initialSearchQuery}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(scaffold: UserProfile(
          userId: userId,
          startPageIndex: startPageIndex,
          initialIndex: initialIndex,
          initialProgramId: programId,
          initialSearchQuery:
          initialSearchQuery,
          isDashPU: isDashPU,
          showBack: showBack)));
    goToPage(context,
        crossRoad: crossRoad,
        transparent: true,
        replaceCurrent: replaceCurrent,
        makeFirst: makeFirst);
  }

  static openPublishedStudyPost(BuildContext context,
      {StudyPost? post,
        bool belongsToUser = false,
        bool replaceCurrent = false,
        bool makeFirst = false,
          required UserInfo? currentUserInfo,
        required bool isProgram,
        s}) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
          scaffold: StudyPostPublishedVSliverView(
              post: post,
              belongsToUser: belongsToUser,
              currentUserInfo: currentUserInfo,
              isProgram: isProgram,
              ),
        ));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static openEditStudyPost(
      BuildContext context, {
        StudyPost? post,
        required Function(StudyPost, bool) upsert,
        bool replaceCurrent = false,
        bool makeFirst = false,
        required UserInfo? userInfo,
            required List<StudyPost> allUserStudys,
        required List<StudyPost> userFavedStudys,
        required bool isProgram,
      }) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
          scaffold: StudyPostEditView(
            post: post,
            upsert: upsert,
            userInfo: userInfo,
                allUserStudys: allUserStudys,
            userFavedStudys: userFavedStudys,
            isProgram: isProgram,
          ),
        ));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static openEditPadNote(
    BuildContext context, {
    required PadNote padNote,
    bool replaceCurrent = false,
    bool makeFirst = false,
  }) {
    CrossRoad crossRoad = CrossRoad(
        fallback: VaudeoPickupLayout(
      scaffold: PadNotesScreen(padNote: padNote),
    ));
    goToPage(context, crossRoad: crossRoad, replaceCurrent: replaceCurrent, makeFirst: makeFirst);
  }

  static goToPage(
      BuildContext context, {
        required CrossRoad crossRoad,
        bool replaceCurrent = false,
        bool makeFirst = false,
        bool transparent = false,
        bool isSignUp = false,
        Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)? transitionsBuilder,
      }) {
    UserType userType = UserType.expert;
    Widget destination = crossRoad.getDestination(userType);
    if (makeFirst) {
      clearRoute(context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OfflineBuilderWrapper(child: destination)),
      );
    } else {
      if (replaceCurrent) {
        Navigator.pushReplacement(
          context,
          transparent
              ? PageRouteBuilder(
            opaque: false,
            pageBuilder: (_, __, ___) => destination,
            transitionsBuilder: transitionsBuilder ??
                    (context, animation, secondaryAnimation, child) => child,
          )
              : MaterialPageRoute(builder: (context) => OfflineBuilderWrapper(child: destination)),
        );
      } else {
        Navigator.push(
          context,
          transparent
              ? PageRouteBuilder(
            opaque: false,
            pageBuilder: (_, __, ___) => destination,
            transitionsBuilder: transitionsBuilder ??
                    (context, animation, secondaryAnimation, child) => child,
          )
              : MaterialPageRoute(builder: (context) => OfflineBuilderWrapper(child: destination)),
        );
      }
    }
  }

  static clearRoute(BuildContext context) {
    Navigator.popUntil(context, (Route<dynamic> route) => route.isFirst);
  }
}

class CrossRoad {
  Widget? business;
  Widget? expert;
  Widget? family;
  Widget? individual;
  Widget? trainer;
  Widget fallback;

  CrossRoad(
      {this.business,
        this.expert,
        this.family,
        this.individual,
        this.trainer,
        required this.fallback});

  Widget getDestination(UserType userType) {
    switch (userType) {
      case UserType.business:
        return business ?? fallback;
      case UserType.expert:
        return expert ?? fallback;
      case UserType.family:
        return family ?? fallback;
      case UserType.individual:
        return individual ?? fallback;
      case UserType.trainer:
        return trainer ?? fallback;
      default:
        return fallback;
    }
  }
}