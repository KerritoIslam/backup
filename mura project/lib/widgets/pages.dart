import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/int.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/signup_model.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/screens/profile/widgets/social_row/social_card/functions/launch_url.dart';
import 'package:mura/screens/program_screens/widgets/personal_plan_pop_up/personal_plan_popup.dart';
import 'package:mura/widgets/checklist/functions/show_checklist_dialog.dart';
import 'package:mura/objects/notification/notification.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/page_position_circles.dart';
import 'package:mura/widgets/program/widgets/main_view_content/widgets/ellipses_tappable.dart';
import 'package:mura/widgets/program_dialog_content/program_dialog_content.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/miscellaneous/constants/assets.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/inner_shadow.dart';
import 'package:mura/widgets/notification_tray/notification_tray.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../controllers/navigation.dart';
import '../miscellaneous/constants/dimensions.dart';
import '../objects/checklist.dart';
import 'glass_container.dart';
import 'swipeable_overline.dart';

enum LeftAction { back, home, none }

enum RightAction { add, custom, notifications, settings, beta, none, muralogo }

enum SecondAction { none, pchat, custom, filter }

class BasePage extends StatefulWidget {
  const BasePage(
      {super.key,
        required this.child,
        this.leftAction = LeftAction.none,
        this.rightAction = RightAction.none,
        this.secondAction = SecondAction.none,
        this.hasAppBar = true,
        this.showAppBar = true,
        this.hasDropdownShadow = true,
        this.overlineTitle = false,
        this.overlineOnSwipeDown,
        this.overlineOnSwipeUp,
        this.title = "",
        this.backgroundImage = Assets.app_background,
        this.padding = EdgeInsets.zero,
        this.onRightAction,
        this.preview,
        this.onAppbarTap,
        this.showChecklist = false,
        this.onLeftAction,
        this.noBackground = false,
        this.isSubsection = false,
        this.resizeToAvoidBottomInset = true,
        this.rightActionChild,
        this.secondActionChild,
        this.showTransparentMuraLogo = false,
        this.accountType = "", 
        this.program,
        this.pageIndex,
        this.sesh});
  final Widget child;
  final LeftAction leftAction;
  final RightAction rightAction;
  final SecondAction secondAction;
  final Widget? rightActionChild;
  final Widget? secondActionChild;
  final VoidCallback? onRightAction;
  final VoidCallback? onLeftAction;
  final VoidCallback? preview;
  final VoidCallback? onAppbarTap;
  final String title;
  final String backgroundImage;
  final EdgeInsets padding;
  final bool showAppBar;
  final bool hasAppBar;
  final bool hasDropdownShadow;
  final bool overlineTitle;
  final VoidCallback? overlineOnSwipeDown;
  final VoidCallback? overlineOnSwipeUp;
  final bool noBackground;
  final bool? resizeToAvoidBottomInset;
  final bool showChecklist;
  final String accountType;
  final bool isSubsection;
  final bool showTransparentMuraLogo;
  final Program? program;
  final Sesh? sesh;
  final int? pageIndex;

  @override
  State<BasePage> createState() => _BasePageState();
}

class _BasePageState extends State<BasePage> {
  final Completer<void> _viewBuiltCompleter = Completer<void>();

  bool showNotification = false;
  bool showChecklistNumber = false;
  double iconSize = kToolbarHeight * 0.65;
  late final ValueNotifier<List<MuraNotification>> _notificationsList;
  UserInfo currentUserInfo = UserInfo();
  late Database database;
  late UserModel userModel;
  bool databaseDownloadCheck = false;
  bool viewHasLoaded = false;
  int checklistIncomplete = 0;
  final GlobalKey<MainPopUpContentState> _spuKey = GlobalKey<MainPopUpContentState>();
  bool? _isGroupProgram;

  @override
  initState() {
    super.initState();
    _notificationsList = ValueNotifier<List<MuraNotification>>([]);
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewBuiltCompleter.complete());
    if(widget.program != null){
      _isGroupProgram = widget.program!.isGroup;
    }
  }

  @override
  void dispose() {
    _notificationsList.dispose();
    super.dispose();
  }

  void _getChecklistNumber() async {
    if (!databaseDownloadCheck) {
      final checklistModel = Checklist(userId: userModel.userId);
      currentUserInfo = UserInfo();

      if (userModel.userId != "") {
        databaseDownloadCheck = true;
        checklistModel.checkCredDegrStatus();
        checklistModel.getGoalStatus();
        checklistModel.getSelfieStatus();
        checklistModel.getPhilosophyStatus();
        checklistModel.getVideoStatus();
        checklistModel.getProgramStatus();
        DocumentSnapshot snapshot =
            await database.downloadUserInfo(userId: userModel.userId);
        currentUserInfo = UserInfo.fromSnapshot(snapshot);
        setState(() {
          checklistIncomplete =
              currentUserInfo.checklist?.getFalseCount() ?? 0;
          showChecklistNumber = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    _viewBuiltCompleter.future.then((_) {
      if (!viewHasLoaded) {
        viewHasLoaded = true;
        _getChecklistNumber();
      }
    });

    return Container(
        height: double.infinity,
        width: double.infinity,
        decoration: widget.noBackground
            ? null
            : BoxDecoration(
            image: DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage(widget.backgroundImage))),
        child: Scaffold(
            backgroundColor: AppColors.transparent,
            resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
            appBar: _customAppBar,
            body: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                      padding: widget.padding,
                      child: Container(child: widget.child))),
              if (showNotification)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() {
                          showNotification = false;
                        }))),
              if (showNotification)
                Positioned(
                  top: 5,
                  right: 5,
                  left: 5,
                  child: ValueListenableBuilder<List<MuraNotification>>(
                    valueListenable: _notificationsList,
                    builder: (context, notifications, _) => NotificationTray(notificationsList: notifications)))
            ])));
  }

  PreferredSizeWidget? get _customAppBar {
    if (widget.hasAppBar) {
      return AppBar(
        centerTitle: true,
        title: _appBarTitle,
        flexibleSpace: widget.showAppBar
            ? InkWell(
              onTap: widget.onAppbarTap,
              child: Container(
                  decoration: BoxDecoration(
                    boxShadow: widget.hasDropdownShadow
                        ? [BoxShadow(
                            color: AppColors.appBarShadow,
                            offset: Offset(0, 2.0),
                            blurRadius: 10.0)]
                        : null),
                  child: InnerShadow(
                    child: Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(Assets.appbar_background),
                          fit: BoxFit.fill),
                  ))),
                ),
            )
            : null,
        backgroundColor: AppColors.transparent,
        elevation: widget.showAppBar ? 4 : 0,
        automaticallyImplyLeading:
            widget.leftAction == LeftAction.home ? false : true,
        leadingWidth: widget.leftAction == LeftAction.home ? iconSize * 2.5 : null,
        leading: _leadingActionWidget,
        actions: _actionsWidget);
    }
    return null;
  }

    Widget get _ellipses => EllipsesTappable(
      isFaved: true,
      program: widget.program,
      isReported: false,
      userId: userModel.userId,
      sesh: widget.sesh,
      onProgramEdit: editButton,
      currentUserInfo: currentUserInfo,
      databasePassed: database,
      showNotification: (ValueNotifier<List<MuraNotification>> incoming) {
        _notificationsList.value = [...incoming.value];
        incoming.addListener(() {
          if (!mounted) return;
          setState(() {
            _notificationsList.value = [...incoming.value];
            showNotification =
                _notificationsList.value.any((n) => !n.alreadyRead);
          });
        });
        setState(() {
          showNotification = true;
        });
      },
    );

  get _leadingActionWidget {
    switch (widget.leftAction) {
      case LeftAction.back:
        return IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: AppColors.appbarIcons, size: iconSize),
          onPressed: () {
            if (widget.isSubsection) {
              widget.preview?.call();
            } else {
              Navigator.pop(context);
              widget.onLeftAction?.call();
            }
          });
      case LeftAction.home:
        return IconButton(
          padding: EdgeInsets.symmetric(
              horizontal: Dimensions.SLIM_MARGIN),
          iconSize: iconSize * 2.5,
          icon: Image.asset(
            widget.showTransparentMuraLogo ? Assets.muralogo_transparent : Assets.muralogo_word,
            height: iconSize * (widget.showTransparentMuraLogo ? 1 : 1.8),
          ),
          onPressed: () => Navigation.goHome(context, userModel.userId, makeFirst: true),
        );
      default:
        return SizedBox.shrink();
    }
  }

  Widget get _appBarTitle {
    if (widget.overlineTitle) {
      return Column(
        children: [
          SwipeableOverline(
            width: 0.11 * MediaQuery.sizeOf(context).shortestSide,
            height: 7,
            onSwipeUp: widget.overlineOnSwipeUp,
            onSwipeDown: widget.overlineOnSwipeDown,
          ),
          TextDisplay(
            text: widget.title,
            textAlign: TextAlign.center,
            fontWeight: FontWeight.w800,
            fontSize: FontSize.appbar,
            fontColor: FontColor.appBar,
          ),
        ]);
    }
    return TextDisplay(
      text: widget.title,
      textAlign: TextAlign.center,
      fontWeight: FontWeight.w800,
      fontSize: FontSize.appbar,
      fontColor: FontColor.appBar,
    );
  }

  List<Widget>? get _actionsWidget {
    if (widget.rightAction != RightAction.none || widget.showChecklist) {
      return <Widget>[
        if (widget.showChecklist) ...[
          _checklistIcon, sp.Space()
        ],
        if (widget.rightAction != RightAction.none &&
            widget.secondAction == SecondAction.pchat)
          _messagePchatIcon,
        if (widget.rightAction != RightAction.none &&
            widget.secondAction == SecondAction.custom &&
            widget.secondActionChild != null)
          widget.secondActionChild!,
        if (widget.rightAction == RightAction.custom &&
            widget.rightActionChild != null)
          widget.rightActionChild!,
        if (widget.rightAction == RightAction.settings)
          IconButton(
              icon: Icon(
                Icons.settings,
                color: AppColors.appbarIcons,
                size: iconSize,
              ),
              onPressed: () => Navigation.goToSettings(context)),
        if (widget.rightAction == RightAction.notifications) ...[
          _bellPchatIcon, sp.Space(spacing: sp.Spacing.small)
        ],
        if (widget.rightAction == RightAction.add)
          Padding(
              padding: EdgeInsets.only(
                  right: Dimensions.NORMAL_MARGIN),
              child: GestureDetector(
                onTap: widget.onRightAction,
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.appbarIcons,
                  size: iconSize,
                ),
              )),
        if (widget.rightAction == RightAction.beta)
          Container(
            padding: EdgeInsets.symmetric(vertical: 14, horizontal: 5),
            width: 70,
            child: Card(
              color: AppColors.mainAccent,
              child: Align(
                child: Text(
                  'Beta',
                  style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        if (widget.rightAction == RightAction.muralogo)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Image.asset(widget.showTransparentMuraLogo ? Assets.muralogo_transparent : Assets.muralogo_word),
          )
      ];
    } else if((widget.program != null && (widget.pageIndex != 0 && widget.pageIndex == 1))|| (widget.sesh != null && widget.pageIndex == 0)){
      return [          Padding(
              padding: EdgeInsets.only(
                  right: Dimensions.NORMAL_MARGIN, top:Dimensions.NORMAL_MARGIN ),
              child: _ellipses
              ),];
    }
    else if((widget.program != null && (widget.pageIndex != 1 && widget.pageIndex == 0))|| (widget.sesh != null && widget.pageIndex != 0)){
      return [          Padding(
              padding: EdgeInsets.only(
                  right: Dimensions.NORMAL_MARGIN,),
              child:IconButton(
          icon: Icon(Icons.edit,
              color: AppColors.appbarIcons, size: iconSize / 1.13),
          onPressed: () {
            editButton();
          })
              ),];
    }
    return null;
  }

  void editButton(){
        if (widget.program!.isEditable) {
      if(widget.program == null) return;
      Navigator.of(context).pop();
      SlidingPopUp.slidingPopUpBottom(context,
          key: _spuKey,
          title: _getSlidingPUTitle,
          child: ProgramEditCreateDialogContent(widget.program!, isEdit: true,
              onIsGroupChange: (bool isGroup) {
            setState(() => _isGroupProgram = isGroup);
            _spuKey.currentState?.setTitle(_getSlidingPUTitle);
          }, onDone: (Program updatedProgram) async {
            await database.updateProgram(updatedProgram.id!, updatedProgram.toMap());
            _popLoadingIndicatorAndForm();
          }),
          height: SlidingPopUpHeight.almostFull);
    } else {
      widget.program!.planHasBeenSet
          ? AppMethods.showToast(context, message: AppLanguage.clientMustFirstRespondToPlan)
          : AppDialog.titledDialog(context,
              height: DialogPopUpHeight.halfPlus,
              title: AppLanguage.updateAgenda,
              content: PersonalProgramNewClientPlanPopUp(
                program: widget.program!,
              ));
    }
  }

    String get _getSlidingPUTitle => _isGroupProgram == null
      ? AppLanguage.newProgram
      : _isGroupProgram!
          ? AppLanguage.groupProgram
          : AppLanguage.personalProgram;

  _popLoadingIndicatorAndForm() {
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  Widget get _messagePchatIcon => Stack(
    children: [
      SizedBox(width: iconSize, height: iconSize + Dimensions.SMALL_SPACE),
      TappableContainer(
          onTap: () => Navigation.goToPchat(context, userId: userModel.userId),
          width: iconSize / 1.22,
          margin: EdgeInsets.only(top: Dimensions.NORMAL_SPACE, right: Dimensions.NORMAL_SPACE),
          child: Image.asset(Assets.pchat)),
      DatabaseWidget(
          databaseCall: database.getUserUnreadChatsCount,
          isDownloadingMap: true,
          loadingIndicator: SizedBox.shrink(),
          pageGenerator: (Map<String, dynamic> rawData) {
            var messages = rawData[AppConstants.content] as int;
            var unreadMessages = messages.thousandsRoundedtoHundredths;
            if (messages != 0) {
              return Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: unreadMessages.length == 1
                          ? Dimensions.SLIM_MARGIN
                          : Dimensions.THIN_MARGIN),
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(Dimensions.HUGE_ROUNDING),
                    color: AppColors
                        .tertiaryAccent, // Replace with your desired color
                  ),
                  child: TextDisplay(
                    text: unreadMessages,
                    fontColor: FontColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }
            return SizedBox.shrink();
          },
          downloadMethod: DownloadMethod.future),
    ]);

  Widget get _bellPchatIcon => DatabaseWidget(
        databaseCall: database.downloadUserNotifications(),
        downloadMethod: DownloadMethod.stream,
        isDownloadingCollection: true,
        showLoading: false,
        pageGenerator: (Map<String, dynamic> rawData) {
          String unread = "";
          List<Map<String, dynamic>> mapList = rawData[AppConstants.content] ?? [];
          _notificationsList.value = mapList
              .map((notif) => MuraNotification.fromMap(notif))
              .toList()
              ..sort(((a, b) => b.timestamp.compareTo(a.timestamp)));
          unread = _notificationsList.value
              .where((notif) => !notif.alreadyRead)
              .length
              .thousandsRoundedtoHundredths;
          return Stack(
            children: [
              TappableContainer(
                margin: EdgeInsets.only(top: Dimensions.SMALL_SPACE, right: Dimensions.SMALL_SPACE),
                child: Icon(
                  showNotification
                    ? Icons.notifications
                    : Icons.notifications_none_rounded,
                  color: AppColors.appbarIcons,
                  size: iconSize),
                onTap: () => setState(() {
                  showNotification = !showNotification;
                })),
            if (unread != "0")
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: unread.length == 1
                          ? Dimensions.SLIM_MARGIN
                          : Dimensions.THIN_MARGIN),
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(Dimensions.HUGE_ROUNDING),
                    color: AppColors.tertiaryAccent, // Replace with your desired color
                  ),
                  child: TextDisplay(
                    text: unread,
                    fontColor: FontColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ]);
        });

  Widget get _checklistIcon => Stack(
    alignment: Alignment.centerLeft,
    children: [
      SizedBox(height: iconSize, width: iconSize),
      TappableContainer(
        width: iconSize / 1.15,
        onTap: () => setState(() {
          showCheckListDialog(context, currentUserInfo.checklist);
        }),
        child: Image.asset('assets/icons/checklist.png'),
      ),
      if (checklistIncomplete != 0)
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: checklistIncomplete.toString().length == 1
                    ? Dimensions.SLIM_MARGIN
                    : Dimensions.THIN_MARGIN),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.HUGE_ROUNDING),
              color:AppColors.tertiaryAccent, // Replace with your desired color
            ),
            child: TextDisplay(
              text: checklistIncomplete.toString(),
              fontColor: FontColor.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
    ]);
}

class SigninPage extends StatefulWidget {
  const SigninPage(
      {super.key,
      required this.child,
        this.cardPadding = EdgeInsets.zero,
        this.leftAction = LeftAction.back});
  final LeftAction leftAction;
  final EdgeInsets cardPadding;
  final Widget child;

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> {
  Color textColor = FontColor.primary.color;

  @override
  Widget build(BuildContext context) {
    return BasePage(
        resizeToAvoidBottomInset: true,
        backgroundImage: Assets.signin_background,
        leftAction: widget.leftAction,
        rightAction: RightAction.beta,
        showAppBar: false,
        child: SingleChildScrollView(
              child: SizedBox(
                height: MediaQuery.of(context).size.height - kToolbarHeight - 25,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 160,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Image.asset(
                              Assets.muralogo_word,
                              height: 150,
                            ),
                          ),
                          Positioned(
                            top: 130,
                            left: 0,
                            right: 0,
                            child: TextDisplay(
                              text: AppLanguage.toMotivate,
                              textAlign: TextAlign.center,
                              fontSize: FontSize.cardTitle,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    sp.Space(
                      spacing: sp.Spacing.xxxlarge,
                    ),
                    Expanded(flex: 5, child: widget.child),
                    Expanded(
                      child: SizedBox(),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: Dimensions.SLIM_MARGIN),
                      child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(children: [
                            TextSpan(
                                text: AppLanguage.acceptPolicies,
                                style: TextStyle(color: FontColor.primary.color)),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: InkWell(
                                onTap: () {
                                  launchWebViewUrl(context,
                                      url: "http://www.mura.fit/policies.html",
                                      muraPolicies: true);
                                },
                                splashColor: AppColors.transparent,
                                highlightColor: AppColors.transparent,
                                onHighlightChanged: (value) {
                                  setState(() {
                                    textColor =
                                    value ? AppColors.mainAccent : FontColor.primary.color;
                                  });
                                },
                                child: Text(
                                  'policies',
                                  style: TextStyle(
                                      color: textColor,
                                      decorationColor: FontColor.primary.color,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      decoration: TextDecoration.underline),
                                ),
                              ),
                            )
                          ])),
                    )
                  ],
                ),
              ),
            )
        );
  }
}

class SignupPage extends StatefulWidget {
  const SignupPage(
      {super.key,
        required this.child,
        required this.showNavigation,
        this.bottom,
        this.cardPadding = EdgeInsets.zero,
        this.leftAction = LeftAction.back,
        this.currentIndex = 1,
        this.count = 0,
        this.canNext,
        this.canPrevious,
        this.onNext,
        this.onPrevious,
        this.returnToSelection,
        this.onDone});
  final bool showNavigation;
  final LeftAction leftAction;
  final EdgeInsets cardPadding;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? returnToSelection;
  final VoidCallback? onDone;
  final Function? canNext;
  final Function? canPrevious;
  final int count;
  final int currentIndex;
  final Widget child;
  final Widget? bottom;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  late SignupModel signupModel;
  Color policiesTextColor = FontColor.primary.color;
  Color compareAccountsTextColor = AppColors.feintText;

  @override
  Widget build(BuildContext context) {
    signupModel = SignupModel.of(context);
    bool isLast = widget.currentIndex == widget.count;
    bool showNavigation = widget.showNavigation;
    return BasePage(
        showTransparentMuraLogo: true,
        resizeToAvoidBottomInset: true,
        accountType: signupModel.accountType,
        backgroundImage: Assets.signin_background,
        leftAction: signupModel.showNavigation && widget.currentIndex == 0 ? LeftAction.none : widget.leftAction,
        rightAction: signupModel.showNavigation ? RightAction.muralogo : RightAction.beta,
        preview:(){
          widget.returnToSelection!();
        },
        isSubsection: showNavigation,
        showAppBar: false,
        padding:  EdgeInsets.zero,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.currentIndex == 1 &&
                signupModel.accountType == AppConstants.expert ||
                widget.currentIndex == 1 &&
                    signupModel.accountType == AppConstants.trainer)
              TextDisplay(
                text: AppLanguage.aboutYouTitle,
                textAlign: TextAlign.center,
                fontSize: FontSize.huge,
                fontWeight: FontWeight.bold,
              ),
            if (widget.currentIndex == 1 &&
                signupModel.accountType == AppConstants.individual ||
                signupModel.accountType != AppConstants.individual &&
                    widget.currentIndex == 2)
              TextDisplay(
                text: AppLanguage.basicInfoTitle,
                textAlign: TextAlign.center,
                fontSize: FontSize.huge,
                fontWeight: FontWeight.bold,
              ),
            if (widget.currentIndex == 3 &&
                signupModel.accountType != AppConstants.individual ||
                widget.currentIndex == 2 &&
                    signupModel.accountType == AppConstants.individual)
              TextDisplay(
                text: AppLanguage.startingGoal,
                textAlign: TextAlign.center,
                fontSize: FontSize.huge,
                fontWeight: FontWeight.bold,
              ),
            if (widget.currentIndex != 0)
              SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(widget.count, (index) {
                    return Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: Dimensions.NORMAL_MARGIN),
                      height: 5,
                      width: 60,
                      decoration: BoxDecoration(
                          color: AppColors.white,
                          boxShadow: index == widget.currentIndex - 1
                              ? [
                            BoxShadow(
                              color: AppColors.shadow,
                              spreadRadius: 0,
                              blurRadius: 4,
                              offset: Offset(
                                  0, 7), // changes position of shadow
                            )
                          ]
                              : null),
                    );
                  }),
                ),
              ),
            sp.Space(spacing: sp.Spacing.large),
            Expanded(
                flex: signupModel.mainInputFlexInt,
                child: _signUpContent),
            if (widget.bottom != null)
              Expanded(
                flex: 1,
                child: widget.bottom ?? Container(),
              ),

            signupModel.showNavigation && MediaQuery.of(context).viewInsets.bottom == 0
                ? Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.only(top: widget.currentIndex == 0 && signupModel.showNavigation ? 25 : 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children:[
                    if (widget.canPrevious!() || widget.currentIndex == 0) ...[
                      Expanded(
                        flex: widget.currentIndex == 2 || widget.currentIndex == 0
                            ? 3
                            : (signupModel.accountType ==
                            AppConstants.individual &&
                            widget.currentIndex == 1)
                            ? 3
                            : (widget.currentIndex == 3 &&
                            signupModel.accountType !=
                                AppConstants.individual)
                            ? 3
                            : 1,
                        child: TappableContainer(
                            margin: EdgeInsets.only(
                                left: Dimensions.NORMAL_MARGIN),
                            height: 34,
                            onTap:(){
                              if(widget.currentIndex == 0){
                                signupModel.showNavigation = false;
                              }else{
                                widget.onPrevious!();
                              }
                            } ,
                            decoration: BoxDecoration(
                                color: Color.fromARGB(
                                    255, 100, 199, 230),
                                borderRadius: BorderRadius.all(
                                    Radius.circular(
                                        Dimensions.CARD_ROUNDING))),
                            child: Center(
                                child: TextDisplay(
                                  text: widget.currentIndex == 0 ? AppLanguage
                                      .accountSelection : (widget.currentIndex == 2 &&
                                      signupModel.accountType !=
                                          AppConstants.individual)
                                      ? AppLanguage.aboutYouTitle
                                      : widget.currentIndex == 3
                                      ? AppLanguage.basicInfoTitle
                                      : (signupModel.accountType ==
                                      AppConstants
                                          .individual &&
                                      widget.currentIndex ==
                                          2)
                                      ? AppLanguage.basicInfoTitle
                                      : AppLanguage
                                      .accountSelection,
                                  fontColor: FontColor.primary,
                                  fontSize: FontSize.large,
                                ))),
                      ),
                      Expanded(
                        child: Container(),
                      )
                    ],
                    if (widget.currentIndex == 0 || signupModel.subSectionIndex == 2 ||
                        signupModel.accountType ==
                            AppConstants.individual) ...[
                      Expanded(
                        child: Container(),
                      ),
                      Expanded(
                        flex: widget.currentIndex == 2 || widget.currentIndex == 0
                            ? 3
                            : ((signupModel.accountType ==
                            AppConstants.individual) &&
                            widget.currentIndex == 1)
                            ? 3
                            : (widget.currentIndex == 3 &&
                            signupModel.accountType !=
                                AppConstants.individual)
                            ? 3
                            : 1,
                        child: TappableContainer(
                            margin: EdgeInsets.only(
                                right: Dimensions.NORMAL_MARGIN),
                            height: 34,
                            onTap: () {
                              if(widget.currentIndex == 0 && signupModel.accountType == AppConstants.family){
                                AppMethods.showToast(context, message: AppLanguage.inAlpha("F-account"));
                              }else if(widget.currentIndex == 0 && signupModel.accountType == AppConstants.business){
                                AppMethods.showToast(context, message: AppLanguage.inAlpha("B-account"));
                              }else{
                                if(widget.currentIndex == 0){
                                  signupModel.showNavigation = true;
                                  if(widget.canNext!()){
                                    widget.onNext!();
                                  }
                                }else{
                                  if ((signupModel.accountType ==
                                      AppConstants.individual &&
                                      widget.currentIndex == 1) ||
                                      (signupModel.accountType !=
                                          AppConstants.individual &&
                                          widget.currentIndex == 2)) {
                                    signupModel.submited = true;
                                  }
                                  if (!isLast) {
                                    if(widget.canNext!()){
                                      widget.onNext!();
                                    }
                                  } else {
                                    widget.onDone!();
                                  }
                                }}
                            },
                            decoration: BoxDecoration(
                                color: (widget.currentIndex == 0 && (signupModel.accountType == AppConstants.family ||signupModel.accountType == AppConstants.business )) ? Colors.grey : AppColors.mainAccent,
                                borderRadius: BorderRadius.all(
                                    Radius.circular(
                                        Dimensions.CARD_ROUNDING))),
                            child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: TextDisplay(
                                    softWrap: true,
                                    text: widget.currentIndex == 0 ? AppLanguage.continueText : (signupModel.accountType ==
                                        AppConstants.individual &&
                                        widget.currentIndex == 2)
                                        ? AppLanguage.completeSignup
                                        : (signupModel.accountType ==
                                        AppConstants
                                            .individual &&
                                        widget.currentIndex == 1)
                                        ? AppLanguage.startingGoal
                                        : widget.currentIndex == 3
                                        ? AppLanguage
                                        .completeSignup
                                        : widget.currentIndex == 2
                                        ? AppLanguage
                                        .startingGoal
                                        : AppLanguage
                                        .basicInfoTitle,
                                    fontColor: FontColor.white,
                                    fontSize: FontSize.large,
                                  ),
                                ))),
                      )
                    ],
                  ],
                ),
              ),
            )
                : const SizedBox(),
            if(signupModel.showNavigation && widget.currentIndex == 0 &&  MediaQuery.of(context).viewInsets.bottom == 0)
              Padding(
                padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
                child:  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(children: [
                      TextSpan(
                          text: AppLanguage.signUpAcceptPolicies,
                          style: TextStyle(color: FontColor.primary.color)),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: InkWell(
                          onTap: () {
                            if(widget.currentIndex == 0){
                              launchWebViewUrl(context,
                                  url: "www.mura.fit/policies");
                            }
                          },
                          splashColor: AppColors.transparent,
                          highlightColor: AppColors.transparent,
                          onHighlightChanged: (value) {
                            setState(() {
                              policiesTextColor = value
                                  ? AppColors.mainAccent
                                  : FontColor.primary.color;
                            });
                          },
                          child: Text(
                            'policies',
                            style: TextStyle(
                                color: policiesTextColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                decorationColor: FontColor.primary.color,
                                decoration:  TextDecoration.underline),
                          ),
                        ),
                      )
                    ])),
              ),
          ],
        ));
  }

  Widget get _signUpContent {
    return Stack(
      children: [
        widget.child,
        if (widget.currentIndex == 0 && !signupModel.showNavigation)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding:  EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN),
              child: InkWell(
                splashColor: AppColors.transparent,
                highlightColor: AppColors.transparent,
                onHighlightChanged: (value) {
                  setState(() {
                    compareAccountsTextColor =
                    value ? AppColors.mainAccent : AppColors.feintText;
                  });
                },
                onTap: () {
                  launchWebViewUrl(context, url: 'www.mura.fit/accounts');
                },
                child: Text(
                  AppLanguage.compareAccounts,
                  style: TextStyle(
                    color: FontColor.primary.color,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class TabbedPage extends StatefulWidget {
  const TabbedPage(
      {super.key,
        required this.tabTitles,
        required this.tabContent,
        this.preambleContent,
        this.tabHeight,
        this.title = "",
        this.rightAction = RightAction.notifications,
        this.secondAction = SecondAction.none,
        this.leftAction = LeftAction.back,
        this.padding = EdgeInsets.zero,
        this.overlineTitle = false,
        this.tabHighlightColor,
        this.overlineOnSwipeDown,
        this.overlineOnSwipeUp,
        this.tabHandler,
        this.onRightAction,
        this.backActionImage,
        this.hasAppBar,
        this.onAppbarTap,
        this.showChecklist = false,
        this.initialTabIndex,
        this.tabController,
        this.onTabPress,
        this.showTransparentMuraLogo = false});

  final SecondAction secondAction;
  final LeftAction leftAction;
  final RightAction rightAction;
  final Function(String? value)? onTabPress;
  final EdgeInsets padding;
  final String title;
  final List<Tab> tabTitles;
  final List<Widget> tabContent;
  final Widget? preambleContent;
  final Function? tabHandler;
  final double? tabHeight;
  final VoidCallback? onRightAction;
  final bool overlineTitle;
  final VoidCallback? overlineOnSwipeDown;
  final VoidCallback? overlineOnSwipeUp;
  final bool? hasAppBar;
  final VoidCallback? onAppbarTap;
  final String? backActionImage;
  final bool showChecklist;
  final int? initialTabIndex;
  final Color? tabHighlightColor;
  final TabController? tabController;
  final bool showTransparentMuraLogo;

  @override
  State<TabbedPage> createState() => _TabbedPageState();
}

class _TabbedPageState extends State<TabbedPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = widget.tabController ??
          TabController(length: widget.tabTitles.length, vsync: this);

    if (widget.initialTabIndex != null) {
      _tabController.animateTo(widget.initialTabIndex!);
    }

    if (widget.tabHandler != null) {
      Future(() {
        setState(() {
          widget.tabHandler!(_tabController.index);
        });
      });
    }
    _tabController.addListener(() {
      if (widget.tabHandler != null) widget.tabHandler!(_tabController.index);
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    if (widget.tabController == null) _tabController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
      showChecklist: widget.showChecklist,
      leftAction: widget.leftAction,
      rightAction: widget.rightAction,
      secondAction: widget.secondAction,
      onRightAction: widget.onRightAction,
      overlineTitle: widget.overlineTitle,
      overlineOnSwipeDown: widget.overlineOnSwipeDown,
      overlineOnSwipeUp: widget.overlineOnSwipeUp,
      title: widget.title,
      onAppbarTap: widget.onAppbarTap,
      hasAppBar: widget.hasAppBar ?? true,
      showTransparentMuraLogo: widget.showTransparentMuraLogo,
      child: Column(
        children: [
          TabBarGlass(
            height: widget.tabHeight,
            child: TabBar(
              labelPadding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
              controller: _tabController,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  Dimensions.CARD_ROUNDING,
                ),
                color: widget.tabHighlightColor ?? AppColors.mainAccent,
              ),
              labelColor: AppColors.buttonText,
              labelStyle: TextStyle(
                  fontSize: widget.tabTitles.length < 3
                      ? FontSize.mainTabTitle.fontSize
                      : FontSize.mainTabTitleCramped.fontSize,
                  fontWeight: FontWeight.bold),
              unselectedLabelColor: AppColors.text,
              onTap: (value) =>
                  widget.onTabPress?.call(widget.tabTitles[value].text),
              tabs: widget.tabTitles,
            ),
          ),
          if (widget.preambleContent != null) widget.preambleContent!,
          Expanded(
              child: Padding(
                padding: widget.padding,
                child: TabBarView(
                  controller: _tabController,
                  children: widget.tabContent,
                ),
              )),
        ],
      ),
    );
  }
}

class SwipeablePage extends StatefulWidget {
  const SwipeablePage(
      {super.key,
        this.title = "",
        this.secondAction = SecondAction.none,
        this.rightAction = RightAction.notifications,
        this.onRightAction,
        this.onLeftAction,
        this.padding = EdgeInsets.zero,
        this.overlineTitle = false,
        this.overlineOnSwipeDown,
        this.overlineOnSwipeUp,
        this.hasAppBar,
        required this.pages,
        this.showPageCircles = false,
        this.initialPageIndex,
        this.preambleContent,
        this.removePreambleIndices,
        this.backgroundImage,
        this.pageController,
        required this.seshProgram});

  final String title;
  final SecondAction secondAction;
  final RightAction rightAction;
  final VoidCallback? onRightAction;
  final VoidCallback? onLeftAction;
  final EdgeInsets padding;
  final bool overlineTitle;
  final VoidCallback? overlineOnSwipeDown;
  final VoidCallback? overlineOnSwipeUp;
  final bool? hasAppBar;
  final List<Widget> pages;
  final bool showPageCircles;
  final int? initialPageIndex;
  final Widget? preambleContent;
  final List<int>? removePreambleIndices;
  final String? backgroundImage;
  final PageController? pageController;
  final Program seshProgram;

  @override
  State<SwipeablePage> createState() => _SwipeablePageState();
}

class _SwipeablePageState extends State<SwipeablePage> {
  late PageController _pageController;
  int pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = widget.pageController ?? PageController();
    pageIndex = widget.initialPageIndex == null ? 0 : widget.initialPageIndex!;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _pageController.jumpToPage(pageIndex));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
        leftAction: LeftAction.back,
        rightAction: widget.rightAction,
        secondAction: widget.secondAction,
        onRightAction: widget.onRightAction,
        onLeftAction: widget.onLeftAction,
        overlineTitle: widget.overlineTitle,
        overlineOnSwipeDown: widget.overlineOnSwipeDown,
        overlineOnSwipeUp: widget.overlineOnSwipeUp,
        title: widget.title,
        hasAppBar: pageIndex == 2 ? false : true,
        backgroundImage: widget.backgroundImage ?? Assets.app_background,
        program: widget.seshProgram,
        pageIndex: pageIndex,
        child: Padding(
            padding: widget.padding,
            child: Column(children: [
              if (widget.preambleContent != null &&
                  !(widget.removePreambleIndices?.contains(pageIndex) ?? false))
                widget.preambleContent!,
              Expanded(
                  child: Stack(children: [
                    PageView(
                      physics: pageIndex == 2
                          ? const NeverScrollableScrollPhysics()
                          : null,
                          controller: _pageController,
                      scrollDirection: Axis.horizontal,
                      onPageChanged: (int newIndex) =>
                          setState(() => pageIndex = newIndex),
                  children: widget.pages,
                    ),
                    if (widget.showPageCircles)
                      Positioned(
                          bottom: MediaQuery.of(context).size.height * 0.0055,
                          child: pageIndex == 1
                              ? Container()
                              : PagePositionCircles(
                              numCircles: widget.pages.length,
                              index: pageIndex))
                  ]))
            ])));
  }
}

class SeshSwipeablePage extends StatefulWidget {
  const SeshSwipeablePage(
      {super.key,
        this.title = "",
        this.secondAction = SecondAction.none,
        this.rightAction = RightAction.notifications,
        this.onRightAction,
        this.onLeftAction,
        this.padding = EdgeInsets.zero,
        this.overlineTitle = false,
        this.overlineOnSwipeDown,
        this.overlineOnSwipeUp,
        this.hasAppBar,
        required this.pages,
        this.showPageCircles = false,
        this.initialPageIndex,
        this.preambleContent,
        this.removePreambleIndices,
        this.backgroundImage,
        this.pageController,
        this.sesh,
        required this.userId});

  final String title;
  final SecondAction secondAction;
  final RightAction rightAction;
  final VoidCallback? onRightAction;
  final VoidCallback? onLeftAction;
  final EdgeInsets padding;
  final bool overlineTitle;
  final VoidCallback? overlineOnSwipeDown;
  final VoidCallback? overlineOnSwipeUp;
  final bool? hasAppBar;
  final List<Widget> pages;
  final bool showPageCircles;
  final int? initialPageIndex;
  final Widget? preambleContent;
  final List<int>? removePreambleIndices;
  final String? backgroundImage;
  final PageController? pageController;
  final Sesh? sesh;
  final String userId;

  @override
  State<SeshSwipeablePage> createState() => _SeshSwipeablePageState();
}

class _SeshSwipeablePageState extends State<SeshSwipeablePage> {
  late PageController _pageController;
  int pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = widget.pageController ?? PageController();
    pageIndex = widget.initialPageIndex == null ? 0 : widget.initialPageIndex!;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _pageController.jumpToPage(pageIndex));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BasePage(
        leftAction: LeftAction.back,
        rightAction: widget.rightAction,
        secondAction: widget.secondAction,
        onRightAction: widget.onRightAction,
        onLeftAction: widget.onLeftAction,
        overlineTitle: widget.overlineTitle,
        overlineOnSwipeDown: widget.overlineOnSwipeDown,
        overlineOnSwipeUp: widget.overlineOnSwipeUp,
        title: widget.title,
        sesh: widget.sesh,
        pageIndex: pageIndex,
        hasAppBar: pageIndex == 1 ? false : true,
        backgroundImage: widget.backgroundImage ?? Assets.app_background,
        child: Padding(
            padding: widget.padding,
            child: Column(children: [
              if (widget.preambleContent != null &&
                  !(widget.removePreambleIndices?.contains(pageIndex) ?? false))
                widget.preambleContent!,
              Expanded(
                  child: Stack(children: [
                    PageView(
                      physics: pageIndex == 1
                          ? const NeverScrollableScrollPhysics()
                          : null,
                          controller: _pageController,
                      scrollDirection: Axis.horizontal,
                      onPageChanged: (int newIndex) =>
                          setState(() => pageIndex = newIndex),
                  children: widget.pages,
                    ),
                    if (widget.showPageCircles)
                      Positioned(
                          bottom: MediaQuery.of(context).size.height * 0.0055,
                          child: pageIndex == 0
                              ? Container()
                              : PagePositionCircles(
                              numCircles: widget.pages.length,
                              index: pageIndex))
                  ]))
            ])));
  }
}