import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/fe_explanation.dart';
import 'package:mura/miscellaneous/constants/village_info_series_messages.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/tab_contents/main_profile_content/widgets/top_row/widgets/motiovator_believer_invite_pu.dart';
import 'package:mura/screens/sign_in/pin_login.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/program_dialog_content/program_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';

class InfoSeriesPopup {
  static void showWelcomDialog(String accountType, String userId, context) {
    String accountTypeString = "-account";
    switch (accountType) {
      case AppConstants.business:
        accountTypeString = "B$accountTypeString";
        break;
      case AppConstants.expert:
        accountTypeString = "E$accountTypeString";
        break;
      case AppConstants.family:
        accountTypeString = "F$accountTypeString";
        break;
      case AppConstants.individual:
        accountTypeString = "I$accountTypeString";
        break;
      case AppConstants.trainer:
        accountTypeString = "T$accountTypeString";
        break;
      default:
        break;
    }
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.hearHear,
        message: AppLanguage.welcomePUMessage,
        title: "Welcome to your new $accountTypeString",
        onOkClick: () => Navigation.goHome(context, userId,
            replaceCurrent: true, isSignUp: true));
  }

  static void showProfilePopUp(context, userInfo, database) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Spacer(),
          Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.profileZero,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer()
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.profile,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.profileOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppDialog.titleBar(AppLanguage.profile, titleFontSize: FontSize.header),
        Padding(
          padding: EdgeInsets.only(
              left: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN),
          child: Expanded(
              child: Center(
                  child: TextDisplay(
            text: AppLanguage.profileTwo,
            textAlign: dialogTextAlignment,
            fontSize: dialogFontSize,
            fontWeight: dialogFontWeight,
            fontColor: dialogFontColor,
          ))),
        )
      ]),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.profile,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.profileThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: BaseButton(
              text: AppLanguage.inviteFirstMotivator,
              onTap: () {
                AppDialog.glassDialog(context,
                    content: MotivatorbelieverInvitePU(
                      isbeliever: false,
                      currentUserInfo: userInfo,
                    ),
                    );
              },
            ),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.profile,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.profileFive,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () {
                  var userInfoSeriesHolder = userInfo.infoSeries;
                  userInfoSeriesHolder!.profile = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.mediumMinus);
  }

  static void showCalendarPopUp(
      context, currentUserInfo, database, userModel) async {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.goalListCalendar,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Center(
              child: TextDisplay(
                text: AppLanguage.calendarOne,
                textAlign: dialogTextAlignment,
                fontSize: dialogFontSize,
                fontWeight: dialogFontWeight,
                fontColor: dialogFontColor,
              )),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.goalListCalendar,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Center(
              child: TextDisplay(
                  text: AppLanguage.calendarTwo,
                  textAlign: dialogTextAlignment,
                  fontSize: dialogFontSize,
                  fontWeight: dialogFontWeight,
                  fontColor: dialogFontColor,
                )),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.gotIt,
                onTap: () async {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.calendar = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context as BuildContext,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.halfMinus);
  }

  static void showMotivatorsPopUp(
      context, userInfoSeriesHolder, currentUserInfo, database, userModel) {
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.gotIt,
        height: DialogPopUpHeight.halfPlus,
        barrierDismissible: false,
        message: AppLanguage.motivatorPUMessage,
        title: AppLanguage.motivators,
        onOkClick: () async => {
              {
                updateMotivators(context, userInfoSeriesHolder, currentUserInfo,
                    database, userModel)
              }
            });
  }

  static void updateMotivators(context, userInfoSeriesHolder, currentUserInfo,
      database, userModel) async {
    userInfoSeriesHolder = currentUserInfo.infoSeries!;
    userInfoSeriesHolder.motivators = true;
    database.updateUserInfoSeries(update: userInfoSeriesHolder.toMap());
    DocumentSnapshot snapshot =
        await database.downloadUserInfo(userId: userModel.userId);
    currentUserInfo = UserInfo.fromSnapshot(snapshot);
  }

  static void showDashPopUp(
      startIndex,
      context,
      UserInfo currentUserInfo,
      database,
      userModel,
      Function() openTextField,
      isGroupProgram,
      spuKey,
      videoController) async {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.dash, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.dashOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.createMyPhilosophy,
                onTap: () async {
                  openTextField();

                  Navigator.pop(context);
                },
              )),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.dash, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.dashTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.uploadAVideo,
                onTap: () async {
                  _selectVideo(context, videoController);
                },
              )),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.dash, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.dashThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: TappableText(
                  textAlign: TextAlign.center,
                  text: AppLanguage.whatIsFE,
                  fontColor: FontColor.hyperlink,
                  onTap: () => Navigation.goToFullScreenPU(context,
                      header: AppLanguage.firstExperienceFE,
                      bodyText: AppLanguage.generalProgramFEExplanation,
                      buttonText: AppLanguage.ok,
                      richText: buildGeneralProgramRichText(context))))
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.dash, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.dashFour,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.dash, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.dashFive,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.createProgram,
                onTap: () async {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.dash = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);
                  Navigator.pop(context);
                  _programPU(
                      context, userModel, database, isGroupProgram, spuKey);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context as BuildContext,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.halfPlus,
        startIndex: startIndex);
  }

  static void _programPU(
      context, userModel, database, isGroupProgram, spuKey) {
      SlidingPopUp.slidingPopUpBottom(
              context,
              key: spuKey,
              height: SlidingPopUpHeight.almostFull,
              title: _getSlidingPUTitle(isGroupProgram),
      child: ProgramEditCreateDialogContent(
          Program.InitializeDraft(userModel),
                  onDone: (Program program) async {
                database
                    .uploadNewProgram(program, userModel.firstName)
                    .then((Map<String, dynamic> uploadedProgramMap) {
                  Program uploadedProgram = Program.fromMap(uploadedProgramMap);
                  _popLoadingIndicatorAndForm(context);
                  Navigation.goToProgramScreens(context,
                      program: uploadedProgram,
                      showPopUpOnEnter: () => AppDialog.messageDialog(context,
                          message: AppLanguage.programPostCreationPopUpMessage,
                  fontSize: FontSize.large));
        });
      }, onIsGroupChange: (bool isGroup) {
        isGroupProgram = isGroup;
        spuKey.currentState?.setTitle(_getSlidingPUTitle(isGroupProgram));
      }),
    );
  }

  static void _popLoadingIndicatorAndForm(context) {
    Navigator.pop(context);
    Navigator.pop(context);
  }

  static String _getSlidingPUTitle(isGroupProgram) => isGroupProgram == null
      ? AppLanguage.newProgram
      : isGroupProgram!
          ? AppLanguage.groupProgram
          : AppLanguage.personalProgram;
  static void _selectVideo(context, videoController) async {
    final video = await AppMethods.importGalleryVideo(
        context: context, timeLimitInMin: null);
    if (video != null) {
      videoController = VideoPlayerController.file(video)..initialize();
    }
  }

  static void showStudyPopUp(
      context, currentUserInfo, database, userModel) async {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.study, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.studyOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.study, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.studyTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.study, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.studyThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.study, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.studyFour,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () async {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.study = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context as BuildContext,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.halfMinus);
  }

  static void showVideoPopUp(
      context, currentUserInfo, database, userModel) async {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.video, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.videoOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.video, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.videoTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.video, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.videoThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () async {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.video = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);

                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context as BuildContext,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.halfMinus);
  }

  static void showEvalPopUp(
      startIndex, context, currentUserInfo, userModel, database) async {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.eval, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.evalOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: TappableText(
                  textAlign: TextAlign.center,
                  text: AppLanguage.whatIsFE,
                  fontColor: FontColor.hyperlink,
                  onTap: () => Navigation.goToFullScreenPU(
                        context,
                        header: AppLanguage.firstExperienceFE,
                        bodyText: AppLanguage.personalProgramFEExplanation,
                        buttonText: AppLanguage.ok,
                        //richText: buildGeneralProgramRichText(context)
                      )))
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.eval, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
              child: Center(
                    child: TextDisplay(
              text: AppLanguage.evalTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Spacer(),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: Center(
                        child: TextDisplay(
                          text: AppLanguage.evalThree,
                          textAlign: dialogTextAlignment,
                          fontSize: dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    ),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeMe,
                onTap: () async {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.eval = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);
                  Navigator.pop(context);
                  Navigation.goHome(context, userModel.userId,
                      replaceCurrent: true, isSignUp: false);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context as BuildContext,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.halfMinus,
        startIndex: startIndex);
  }

  static void showHomePopUp(currentUserInfo, database, context) {
   //  const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    String userName = currentUserInfo.firstName;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Spacer(),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: Center(
                        child: TextDisplay(
                          text: userName + AppLanguage.homeZero,
                          textAlign: dialogTextAlignment,
                          fontSize: dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    ),
            ),
          ), Spacer()],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.home, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN),
              child: Center(
                        child: TextDisplay(
                          text: AppLanguage.homeOne,
                          textAlign: dialogTextAlignment,
                          fontSize: dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    ),
            ),
          )],
      ),
             Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.home, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN),
              child: Center(
                        child: TextDisplay(
                          text: AppLanguage.homeTwo,
                          textAlign: dialogTextAlignment,
                          fontSize: dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    ),
            ),
          )]),
       Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.home, titleFontSize: FontSize.header),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN),
              child: Center(
                        child: TextDisplay(
                          text: AppLanguage.homeThree,
                          textAlign: dialogTextAlignment,
                          fontSize: dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    ),
            ),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.home = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.smallPlus);
  }

  static void showTrackPopUp(database, context, currentUserInfo, userModel) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.track, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.trackOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.track, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.trackTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.track, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.trackThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.track, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.trackFour,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.track, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.trackFive,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () async {
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.track = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.halfMinus);
  }

  static void showSeshTrackPopUp(
      context, database, userModel, currentUserInfo) {
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.gotIt,
        height: DialogPopUpHeight.halfMinus,
        barrierDismissible: false,
        message: AppLanguage.seshTrackPUMessage,
        title: AppLanguage.seshTrack,
        onOkClick: () async =>
            {updateSeshSeries(database, userModel, currentUserInfo)});
  }

  static void showProgramTrackPopUp(
      context, database, userModel, currentUserInfo) {
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.gotIt,
        height: DialogPopUpHeight.half,
        barrierDismissible: false,
        message: AppLanguage.programTrackPUMessage,
        title: AppLanguage.programTrack,
        onOkClick: () async =>
            {updateProgramSeries(database, userModel, currentUserInfo)});
  }

  static void updateSeshSeries(database, userModel, currentUserInfo) async {
    DocumentSnapshot snapshot =
        await database.downloadUserInfo(userId: userModel.userId);
    currentUserInfo = UserInfo.fromSnapshot(snapshot);
    var userInfoSeriesHolder = currentUserInfo.infoSeries;
    userInfoSeriesHolder!.seshTrack = true;
    database.updateUserInfoSeries(update: userInfoSeriesHolder.toMap());
  }

  static void updateProgramSeries(database, userModel, currentUserInfo) async {
    DocumentSnapshot snapshot =
        await database.downloadUserInfo(userId: userModel.userId);
    currentUserInfo = UserInfo.fromSnapshot(snapshot);
    var userInfoSeriesHolder = currentUserInfo.infoSeries;
    userInfoSeriesHolder!.programTrack = true;
    database.updateUserInfoSeries(update: userInfoSeriesHolder.toMap());
  }

  static void showPchatPopUp(context, currentUserInfo, database) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.pchat, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Center(
                child: TextDisplay(
              text: AppLanguage.pchatOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            )),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.pchat, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.pchatTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.pchat = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.smallPlus);
  }

  static void showVillagePopUp(context, currentUserInfo, database) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;

    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Spacer(),
          Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.villageZero,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer()
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.village,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.villageOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.village,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.villageTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.village,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.villageThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.village,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(child: buildVillageFourRichText(context))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.village,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(child: buildVillageFiveRichText(context))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.village,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.villageSix,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.village = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.mediumPlus);
  }

  static void showSettingsPopUp(context, currentUserInfo, database) {
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.gotIt,
        height: DialogPopUpHeight.smallPlus,
        barrierDismissible: false,
        message: AppLanguage.settingsPUMessage,
        title: AppLanguage.settings,
        onOkClick: () async =>
            {_updateSettingsSeries(currentUserInfo, database)});
  }

  static void _updateSettingsSeries(currentUserInfo, database) {
    var userInfoSeriesHolder = currentUserInfo.infoSeries;
    userInfoSeriesHolder!.settings = true;
    database.updateUserInfoSeries(update: userInfoSeriesHolder.toMap());
  }

  static void showAccountPopUp(context, currentUserInfo, database) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;

    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.accountCapital,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.accountOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.verifyIdentity,
                onTap: () {
                  // Need to implement verify ID button here
                },
              )),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.accountCapital,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.accountTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.verifyCertLice,
                onTap: () {
                  // Need to implement verify cert/license button here
                },
              )),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.accountCapital,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.accountThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.verifyDegree,
                onTap: () {
                  // Need to implement verify degree button here
                },
              )),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.accountCapital,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.accountFour,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.createMyPurse,
                onTap: () {
                  // Harsh & Zubair will work on what this button connects to. If user clicks back or exit setup, continue with account 4 below
                },
              )),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.accountCapital,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.accountFive,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.accountCapital,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.accountSix,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.account = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.half);
  }

  static void showSeshPopUp(context, currentUserInfo, database) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;
    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.sesh, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.seshOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.sesh, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.seshTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.sesh, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.seshThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.sesh, titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.seshFour,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.takeALookAround,
                onTap: () {
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.sesh = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.half);
  }

  static void showProgramPopUp(context, currentUserInfo, database, userModel) {
    // const dialogSizeRatio = 0.9;
    const TextAlign dialogTextAlignment = TextAlign.center;
    const FontSize dialogFontSize = FontSize.header;
    const FontWeight dialogFontWeight = FontWeight.bold;
    const FontColor dialogFontColor = FontColor.button;

    final List<Widget> widgetList = [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.program,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.programOne,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.program,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.programTwo,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.program,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.programThree,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.program,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.programFour,
              textAlign: dialogTextAlignment,
              fontSize: dialogFontSize,
              fontWeight: dialogFontWeight,
              fontColor: dialogFontColor,
            ))),
          )
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialog.titleBar(AppLanguage.program,
              titleFontSize: FontSize.header),
          Padding(
            padding: EdgeInsets.only(
                left: Dimensions.NORMAL_MARGIN,
                right: Dimensions.NORMAL_MARGIN),
            child: Expanded(
                child: Center(child: buildProgramFiveRichText(context))),
          ),
          Spacer(),
          Padding(
              padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
              child: BaseButton(
                text: AppLanguage.returnToProfile,
                onTap: () async {
                  DocumentSnapshot snapshot =
                      await database.downloadUserInfo(userId: userModel.userId);
                  currentUserInfo = UserInfo.fromSnapshot(snapshot);
                  var userInfoSeriesHolder = currentUserInfo.infoSeries;
                  userInfoSeriesHolder!.program = true;
                  database.updateUserInfoSeries(
                      update: userInfoSeriesHolder.toMap());
                  Navigation.openProfile(context, userId: userModel.userId);
                },
              )),
        ],
      ),
    ];
    AppDialog.multiPageSwipeableDialog(context,
        pages: widgetList,
        barrierDismissible: false,
        height: DialogPopUpHeight.mediumPlus);
  }

  static void showSeshChatPopUp(context, currentUserInfo, database, userModel) {
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.gotIt,
        height: DialogPopUpHeight.smallPlus,
        barrierDismissible: false,
        message: AppLanguage.seshChatPUMessage,
        title: AppLanguage.seshChat,
        onOkClick: () async =>
            {_updateSeshChatSeries(currentUserInfo, database, userModel)});
  }

  static void _updateSeshChatSeries(
      currentUserInfo, database, userModel) async {
    DocumentSnapshot snapshot =
        await database.downloadUserInfo(userId: userModel.userId);
    currentUserInfo = UserInfo.fromSnapshot(snapshot);
    var userInfoSeriesHolder = currentUserInfo.infoSeries;
    userInfoSeriesHolder!.seshChat = true;
    database.updateUserInfoSeries(update: userInfoSeriesHolder.toMap());
  }

  static void showProgramChatPopUp(
      context, database, userModel, currentUserInfo) {
    AppDialog.titleButtonDialog(context,
        buttonText: AppLanguage.gotIt,
        height: DialogPopUpHeight.halfMinus,
        barrierDismissible: false,
        message: AppLanguage.programChatPUMessage,
        title: AppLanguage.programChat,
        onOkClick: () async =>
            {_updateProgramChatSeries(database, userModel, currentUserInfo)});
  }

  static void _updateProgramChatSeries(
      database, userModel, currentUserInfo) async {
    DocumentSnapshot snapshot =
        await database.downloadUserInfo(userId: userModel.userId);
    currentUserInfo = UserInfo.fromSnapshot(snapshot);
    var userInfoSeriesHolder = currentUserInfo.infoSeries;
    userInfoSeriesHolder!.programChat = true;
    database.updateUserInfoSeries(update: userInfoSeriesHolder.toMap());
  }

  static void showPinLoginPopUp(BuildContext context, String userId, String userPin,{VoidCallback? onPop, VoidCallback? onPinSucess}) {
    bool isSucess = false;
    AppDialog.glassDialog(context,
        fullScreen: true,
        useSafeArea: false,
        content: PopScope(
          canPop: true,
          onPopInvoked: (_) {
            if (isSucess) return;
            if (onPop != null) {
              onPop();
            } else {
            UserAuthentication.signOut();
            Navigation.goToSignIn(context, makeFirst: true);
          }
          },
          child: PinLoginContent(
              userid: userId,
              userPinEncrypted: userPin,
              isDialog: true,
              onPinSucess: () {
              isSucess = true;
              Navigator.pop(context);
              onPinSucess?.call();
            }),
        ));
  }
}

Future<String?> getAlpha2Code(double latitude, double longitude) async {
  try {
    // Perform the reverse geocoding to get address information from coordinates
    List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
    
    // Assuming the first result is the most relevant
    Placemark place = placemarks.first;
    // Return the ISO country code
    return place.isoCountryCode; // This is the alpha2Code
  } catch (e) {
    debugPrint("Failed to get alpha2Code: $e");
    return null;
  }
}