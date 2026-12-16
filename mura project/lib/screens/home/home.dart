import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/controllers/firebase/on_offline.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/model_initializer.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/profile_restriction.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/vaudeo/screens/pickup/pickup_layout.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/pages.dart';
import 'package:mura/widgets/popups/hold_down_info_popup.dart';
import 'package:mura/widgets/popups/info_series_popup.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/screens/sign_in/pin_login.dart';

class HomePage extends StatefulWidget {
  final String userId;
  final bool isSignUp;
  final bool isNotification;
  final String userPin;
  const HomePage({super.key, required this.userId, required this.isSignUp,this.isNotification = false, this.userPin = ''});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final Completer<void> _viewBuiltCompleter = Completer<void>();
  late AnimationController _animationController;

  late Database database;
  late UserInfo currentUserInfo;
  late bool _didInitializeModel;

  late Animation _animation;
  bool hasUpdatedFCMtoken = false;
  bool viewHasLoaded = false;
  bool homePopUp = false;
  bool homeCheck = false;
  bool databaseDownloadCheck = false;
  @override
  void initState() {
    _didInitializeModel = false;
    _animationController = AnimationController(vsync: this, duration: Duration(seconds: 2));
    _animationController.repeat(reverse: true);
    _animation = Tween(begin: 2.0, end: 15.0).animate(_animationController)
      ..addListener(() {
        setState(() {});
      });
    startKeepAlive(context, widget.userId);
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewBuiltCompleter.complete();
      _checkPinState();
    });
  }

  @override
  void didChangeDependencies() {
    _didInitializeModel = UserModel.of(context).userId.isNotEmpty && UserModel.of(context).userId == widget.userId;
    ModelInitializer.of(context: context, didInit: _didInitializeModel);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _checkPinState () async {
    bool? isPinUnlockedState = await AppPreferences.getPinUnlockedState() ?? false;

    if (!isPinUnlockedState) {
      AppDialog.glassDialog(
        fullScreen: true,
        context, 
        useSafeArea: false,
        content: PinLoginContent(
          userPinEncrypted: widget.userPin, 
          userid: widget.userId,
          isShowSignOut: true, 
          isShowBackArrow: false,
          onPinSucess: () {
            Navigator.of(context).pop();
            setState(() {
            AppPreferences.setPinUnlockedState(true);
            });
          }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    if (userModel.userId.isNotEmpty) updateFCMToken();
    bool fullProfileRestriction = userModel.profileRestriction?.type == RestrictionType.full;
    bool villageProfileRestriction = userModel.profileRestriction?.type == RestrictionType.village;
    bool seekProfileRestriction = userModel.profileRestriction?.type == RestrictionType.seek;

    if (userModel.userId.isNotEmpty) {
      _viewBuiltCompleter.future.then((_) async {
        if (!viewHasLoaded) {
          viewHasLoaded = true;
          await Future.delayed(Duration(seconds: 2), () async {
            if (widget.isSignUp) {
              Navigation.openProfile(context, userId: userModel.userId);
            } else {
              if (!databaseDownloadCheck) {
                currentUserInfo = UserInfo();

                databaseDownloadCheck = true;
                DocumentSnapshot snapshot = await database.downloadUserInfo(userId: userModel.userId);
                currentUserInfo = UserInfo.fromSnapshot(snapshot);
                Future.delayed(Duration(seconds: 0), () {
                  homeCheck = currentUserInfo.infoSeries?.home ?? false;
                  if (homeCheck == false && homePopUp == false  && !widget.isNotification) {
                    homePopUp = true;
                    InfoSeriesPopup.showHomePopUp(currentUserInfo, database, context);
                  }
                });
              }
            }
          });
        }
        //
      });
      return VaudeoPickupLayout(
              isNotification: widget.isNotification,
              scaffold: BasePage(
                  leftAction: LeftAction.none,
                  padding: EdgeInsets.only(
                      bottom: Dimensions.NORMAL_MARGIN,
                      left: Dimensions.SLIM_MARGIN,
                      right: Dimensions.SLIM_MARGIN),
                  hasAppBar: false,
                  backgroundImage: Assets.home_background,
                  child: SafeArea(
                    child: Stack(children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                                          Expanded(
                                child: _homeCard(
                                  onTap: () => fullProfileRestriction
                                      ? null
                                      : Navigation.goToTrack(context,
                                          userId: userModel.userId, previousPage: AppConstants.home),
                                  imagePath: Assets.home_track,
                                  text: AppLanguage.track,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Space(
                                customWidth: 15,
                              ),
                              Expanded(
                                child: _homeCard(
                                  onTap: () => fullProfileRestriction
                                      ? null
                                      : Navigation.goToPchat(context, userId: userModel.userId),
                                  imagePath: Assets.home_pchat,
                                  text: AppLanguage.pchat,
                                  fit: BoxFit.contain,
                                ),
                                ),
                              ]),
                            )),
                          Expanded(
                            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              Expanded(
                                child: _homeCard(
                                  onTap: () => fullProfileRestriction
                                      ? null
                                      : Navigation.openProfile(context, userId: userModel.userId),
                                  imagePath: Assets.home_profile,
                                  text: AppLanguage.profile,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Space(
                                customWidth: 15,
                              ),
                              Expanded(
                                  child: _homeCard(
                                onTap: () => fullProfileRestriction || villageProfileRestriction
                                    ? null
                                    : Navigation.goToVillage(context, userId: userModel.userId),
                                imagePath: Assets.home_village,
                                text: AppLanguage.village,
                                fit: BoxFit.cover,
                              )),
                            ]),
                          )
                        ],
                      ),
                      _centerButton(context, seekProfileRestriction, fullProfileRestriction),
                    ]),
                  )),
            );
    } else {
      return LoadingIndicator();
    }
  }

  _homeCard({
    required VoidCallback onTap,
    required String text,
    required String imagePath,
    required BoxFit fit,
  }) {
    return SectionContainer(
      onTap: onTap,
      alternateColor: AppColors.transparent,
      boxShadowColor: AppColors.white.withOpacity(0.5),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 20.0,
                    right: 20,
                    top: 78,
                    bottom: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              opacity: 0.85,
                              image: AssetImage(
                                imagePath,
                              ),
                              fit: fit,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ShaderMask(
                          blendMode: BlendMode.srcATop,
                          shaderCallback: (bounds) => const SweepGradient(colors: [
                            Color(0xff20334e),
                            Color(0xffb1e4fc),
                            Color(0xff20334e),
                            Color(0xffb1e4fc),
                            Color(0xff20334e),
                            Color(0xffb1e4fc),
                            Color(0xffb1e4fc),
                          ], stops: [
                            0.1,
                            0.2,
                            0.5,
                            0.6,
                            0.7,
                            0.9,
                            1
                          ], center: Alignment.topRight)
                              .createShader(bounds),
                          child: TextDisplay(
                            text: text.toUpperCase(),
                            fontWeight: FontWeight.w800,
                            fontSize: FontSize.appbar,
                            fontFamily: FontFamily.price,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (imagePath == Assets.home_pchat)
            Positioned(
              right: 0,
              top: 0,
              child: GestureDetector(
                onTap: () => Navigation.goToSettings(context),
                child: Container(
                  margin: EdgeInsets.only(left: 120),
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                      image: DecorationImage(
                    image: AssetImage(Assets.home_settings),
                    fit: BoxFit.cover,
                  )),
                ),
              ),
            )
        ],
      ),
    );
  }

  _centerButton(BuildContext context, bool seekProfileRestriction, bool fullProfileRestriction) {
    final shortestScreenDimension = MediaQuery.of(context).size.shortestSide;
    final outerCircleDiameter = 0.5 * shortestScreenDimension;
    final smallerCircleDiameter = 0.75 * outerCircleDiameter;
    // final logoSize = 0.8 * smallerCircleDiameter;

    return Center(
      child: TappableContainer(
        onTap: () => seekProfileRestriction || fullProfileRestriction
            ? null
            : Navigation.goToSeek(context),
        height: outerCircleDiameter,
        width: outerCircleDiameter,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xffDDE4E8),
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 7,
            )),
        child: Center(
          child: MuraSeekAnimationLogo(animation: _animation,smallerCircleDiameter: smallerCircleDiameter),
        ),
      ),
    );
  }


  updateFCMToken() {
    if (!hasUpdatedFCMtoken) {
      hasUpdatedFCMtoken = true;
      AppPreferences.getFCMtoken().then((value) {
        if (value.isNotEmpty) database.updateFcmToken(value);
      });
    }
  }

}

class MuraSeekAnimationLogo extends StatefulWidget {
  const MuraSeekAnimationLogo({
    super.key,
    required Animation animation,
    required this.smallerCircleDiameter,
  }) :  _animation = animation;

  final Animation _animation;
  final double smallerCircleDiameter;

  @override
  State<MuraSeekAnimationLogo> createState() => _MuraSeekAnimationLogoState();
}

class _MuraSeekAnimationLogoState extends State<MuraSeekAnimationLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoAnimation;

  @override
  void initState() {
        _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20), // Total time for one cycle (both images)
    )..repeat(); // Repeat the animation indefinitely
    _logoAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedOpacity(
          opacity: _logoAnimation.value >= 0.5 ? 1 : 0,
          duration:  Duration(milliseconds: 2000),
          child: Container(
            decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.white,
                    offset: Offset(4, 4),
                    spreadRadius: widget._animation.value,
                    blurRadius: widget._animation.value,
                  )
                ],
                shape: BoxShape.circle,
                image: DecorationImage(
                    image: AssetImage(Assets.seek_logo),opacity: 0.6, fit: BoxFit.cover),
                gradient:
                    LinearGradient(begin: Alignment.topLeft, end: Alignment.centerRight, colors: [
                  Colors.grey.shade100,
                  Colors.grey.shade300,
                  Colors.grey.shade500,
                  Colors.grey.shade500,
                ], stops: const [
                  0.2,
                  0.5,
                  1,
                  1,
                ])),
            height: widget.smallerCircleDiameter,
            width: widget.smallerCircleDiameter,
            child: Center(
                child: HoldDownInfoPU(
                    logoTitle: AppLanguage.homeVisit,
                    explanation: AppLanguage.homeVisit,
                    child: Container())
                    ),
          ),
        ),
        AnimatedOpacity(
          opacity: _logoAnimation.value < 0.5 ? 1 : 0,
          duration: const Duration(milliseconds: 2000),
          child: Container(
            decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.white,
                    offset: Offset(4, 4),
                    spreadRadius: widget._animation.value,
                    blurRadius: widget._animation.value,
                  )
                ],
                shape: BoxShape.circle,
                image: DecorationImage(
                    image: AssetImage(Assets.muralogo_vertical_and_ios),opacity: 0.6, fit: BoxFit.cover),
                gradient:
                    LinearGradient(begin: Alignment.topLeft, end: Alignment.centerRight, colors: [
                  Colors.grey.shade100,
                  Colors.grey.shade300,
                  Colors.grey.shade500,
                  Colors.grey.shade500,
                ], stops: const [
                  0.2,
                  0.5,
                  1,
                  1,
                ])),
            height: widget.smallerCircleDiameter,
            width: widget.smallerCircleDiameter,
            child: Center(
                child: HoldDownInfoPU(
                    child: Container(),
                    logoTitle: AppLanguage.homeVisit,
                    explanation: AppLanguage.homeVisit)
                    ),
          ),
        ),
      ],
    );
  }
}
