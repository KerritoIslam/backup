import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:mura/widgets/avatar.dart';
import 'package:mura/widgets/delayed_text_display.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/page_position_circles.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/text_display.dart';
import '../../miscellaneous/constants/app_language.dart';
import '../buttons.dart';

enum DialogPopUpHeight {
  full,
  almostFull,
  large,
  largeMinus,
  mediumPlus,
  medium,
  mediumMinus,
  halfPlus,
  half,
  halfMinus,
  smallPlus,
  small,
  smallMinus,
  extraSmall
}

class AppDialog{
  static const dialogSizeRatio = 0.9;
  static const TextAlign dialogTextAlignment = TextAlign.center;
  static const FontSize dialogFontSize = FontSize.header;
  static const FontWeight dialogFontWeight = FontWeight.bold;
  static const FontColor dialogFontColor = FontColor.button;

  // Main building block dialog that most other dialogs implement
  static baseDialog(BuildContext context, {required Widget contentBox, barrierDismissible = true, useSafeArea = true}) async {
    await showDialog(
        context: context,
        barrierDismissible: barrierDismissible,
        useSafeArea: useSafeArea,
        barrierColor: Colors.black54.withOpacity(0.1),
        builder: (BuildContext context){
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Builder(
              builder: (context) { 
                return Scaffold(
                  backgroundColor: Colors.transparent,
                  body: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => barrierDismissible ? Navigator.of(context).pop() : null,
                    child: GestureDetector(
                      onTap: () {},
                      child: Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
                        ),
                        elevation: 0,
                        backgroundColor: Colors.transparent,
                        insetPadding: EdgeInsets.zero,
                        child: contentBox,
                      )
                    )
                  )
                );
              }
            )
          );
        }
    );
  }

  // Common styling for our dialogs
  static glassDialog(
    BuildContext context, {
      required Widget content,
      bool roundTop = true,
      bool roundBottom = true,
      bool useSafeArea = true,
      DialogPopUpHeight? height,
      double? customHeight,
      bool fullScreen = false,
      barrierDismissible = true,
  }) async {
    double size = MediaQuery.of(context).size.width * (fullScreen ? 1 : dialogSizeRatio);
    await baseDialog(
        context,
        useSafeArea: useSafeArea,
        contentBox: GlassContainer(
          height: fullScreen ? MediaQuery.of(context).size.height 
            : height != null ? _getHeight(context, height) 
            : customHeight ?? size,
          width: size,
          rounding: fullScreen ? BorderRadius.all(Radius.zero) : BorderRadius.vertical(
              top: roundTop? Radius.circular(Dimensions.CARD_ROUNDING): Radius.zero,
              bottom: roundBottom? Radius.circular(Dimensions.CARD_ROUNDING) : Radius.zero
          ),
          child: content,
        ),
        barrierDismissible: barrierDismissible
    );
  }

  // Dialog with title
  static titledDialog(BuildContext context, {
    required String title,
    required Widget content,
    DialogPopUpHeight? height,
    FontSize? titleFontSize,
    bool barrierDismissible = true,
    bool fullscreen = false,
    EdgeInsets? padding,
  }){
    glassDialog(
        context,
        height: height,
        roundTop: false,
        barrierDismissible: barrierDismissible,
        fullScreen: fullscreen,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            titleBar(title, titleFontSize: titleFontSize, padding: padding),
            sp.Space(),
            Expanded(child: content)
          ],
        )
    );
  }

  // Basic message dialog
  static messageDialog(BuildContext context, {
    required String message,
    DialogPopUpHeight? height,
    String buttonText = AppLanguage.ok, 
    VoidCallback? onOkClick,
    FontSize? fontSize
  }) {
    glassDialog(
        context,
        height: height,
        content: Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                    child: Center(
                        child: TextDisplay(
                          text: message,
                          textAlign: dialogTextAlignment,
                          fontSize: fontSize ?? dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    )
                ),
                sp.Space(),
                BaseButton(
                  text: buttonText,
                  onTap: (){
                    Navigator.pop(context);
                    if(onOkClick != null) onOkClick();
                  },
                )
              ],
            )
        )
    );
  }

  static titleButtonDialog(BuildContext context, {
    required String message,
    required String title,
    FontSize? titleFontSize,
    DialogPopUpHeight? height,
    String buttonText = AppLanguage.ok, 
    VoidCallback? onOkClick,
    FontSize? fontSize,
    barrierDismissible = true,
  }) {
    glassDialog(
        context,
        height: height,
        barrierDismissible: barrierDismissible,
        content: Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                titleBar(title, titleFontSize: FontSize.header),
                Expanded(
                    child: Center(
                        child: TextDisplay(
                          text: message,
                          textAlign: dialogTextAlignment,
                          fontSize: fontSize ?? dialogFontSize,
                          fontWeight: dialogFontWeight,
                          fontColor: dialogFontColor,
                        )
                    )
                ),
                sp.Space(),
                BaseButton(
                  text: buttonText,
                  onTap: (){
                    Navigator.pop(context);
                    if(onOkClick != null) onOkClick();
                  },
                )
              ],
            )
        )
    );
  }



  static multiPageSwipeableDialog(BuildContext context, {
    String? title,
    required List<Widget> pages,
    DialogPopUpHeight? height,
    FontSize? titleFontSize,
    bool barrierDismissible = true,
    int? startIndex
  }) {
    glassDialog(
      context,
      height: height,
      roundTop: false,
      barrierDismissible: barrierDismissible,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            titleBar(title, titleFontSize: titleFontSize),
          ],
          sp.Space(),
          Expanded(
            child: MultiPageSwipeableDialogPages(pages: pages, startIndex: startIndex ?? 0)
          )
        ],
      )
    );
  }

  static yesNoDialog(BuildContext context, {required String message, required VoidCallback onYesClick, String? noOverride,String? yesOverride,bool buttonsSwitched = false}) {
    twoButtonDialog(context,
      message: message,
      leftButtonColor: buttonsSwitched ? AppColors.stopAccent :AppColors.mainAccent,
      leftButtonMessage: buttonsSwitched ? noOverride ?? AppLanguage.no : yesOverride ?? AppLanguage.yes,
      onLeftClick: (){
        if(!buttonsSwitched){
          onYesClick();
        }
      },
      rightButtonColor: buttonsSwitched ? AppColors.mainAccent: AppColors.stopAccent,
      rightButtonMessage: buttonsSwitched ? yesOverride ?? AppLanguage.yes : noOverride ?? AppLanguage.no,
      onRightClick: (){
        if(buttonsSwitched){
          onYesClick();
        }
      }
    );
  }

  static twoButtonDialog(BuildContext context, {
    required String message,
    required leftButtonColor,
    required leftButtonMessage,
    required VoidCallback onLeftClick,
    required rightButtonColor,
    required rightButtonMessage,
    required VoidCallback onRightClick,
    barrierDismissible = true,
    String? title,
    DialogPopUpHeight? height,
    FontSize? fontSize
  }) {
    return multiButtonDialog(
      context,
      message: message,
      buttonColors: [leftButtonColor, rightButtonColor],
      buttonMessages: [leftButtonMessage, rightButtonMessage],
      buttonOnClicks: [onLeftClick, onRightClick],
      barrierDismissible: barrierDismissible,
      title: title,
      height: height,
      fontSize: fontSize
    );
  }

  static multiButtonDialog(BuildContext context, {
    required String message,
    required List<Color> buttonColors,
    required List<String> buttonMessages,
    required List<VoidCallback> buttonOnClicks,
    barrierDismissible = true,
    String? title,
    DialogPopUpHeight? height,
    FontSize? fontSize
  }) {
    if (title != null) {
      return titledDialog(
        context,
        title: title,
        height: height,
        content: _multiButtonContent(
          context,
          message: message,
          buttonColors: buttonColors,
          buttonMessages: buttonMessages,
          buttonOnClicks: buttonOnClicks,
          fontSize: fontSize,
        )
      );
    } else {
      return glassDialog(
        context,
        barrierDismissible: barrierDismissible,
        height: height,
        content: _multiButtonContent(
          context,
          message: message,
          buttonColors: buttonColors,
          buttonMessages: buttonMessages,
          buttonOnClicks: buttonOnClicks,
          fontSize: fontSize,
        )
      );
    }
  }

  static Widget _multiButtonContent(BuildContext context, {
    required String message,
    required List<Color> buttonColors,
    required List<String> buttonMessages,
    required List<VoidCallback> buttonOnClicks,
    FontSize? fontSize
  }) => 
    Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: TextDisplay(
                text: message,
                textAlign: dialogTextAlignment,
                fontSize: fontSize ?? dialogFontSize,
                fontWeight: dialogFontWeight,
                fontColor: dialogFontColor,
              )
            )
          ),
          sp.Space(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimensions.NORMAL_MARGIN),
            child: Row(
              children: 
                List.generate(buttonColors.length, (index) {
                  return Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: BaseButton(
                            text: buttonMessages[index],
                            color: buttonColors[index],
                            onTap: (){
                              Navigator.pop(context);
                              buttonOnClicks[index]();
                            },
                          ),
                        ),
                        if (index != buttonColors.length - 1)
                          sp.Space()
                      ]
                    )
                  );
                })
            )
          )
        ],
      )
    );

  static takePhotoVideoOrSelectImageDialogContent(context, {bool showExit = true, required VoidCallback onTapTakePhoto, VoidCallback? onTapFromCameraRoll, VoidCallback? onTapTakeVideo, bool photoVideo = false}){
    return Column(
      children: [
        if (showExit)
          Padding(
              padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN, right: Dimensions.NORMAL_MARGIN),
              child: DialogExitButton(onTap: ()=> {Navigator.pop(context)})
          ),
        sp.Space(spacing: sp.Spacing.xxxlarge),
        Expanded(
            child: Padding(
                padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                child: TrackButton(
                    text: AppLanguage.takePhoto,
                    color: AppColors.mainAccent,
                    fontSize: FontSize.large,
                    onTap: () => onTapTakePhoto(),
                    width: 400
                )
            )
        ),
        sp.Space(spacing: sp.Spacing.xlarge),
        photoVideo 
          ? Expanded(
              child: Padding(
                  padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                  child: TrackButton(
                      text: AppLanguage.recordVideo,
                      color: AppColors.mainAccent,
                      fontSize: FontSize.large,
                      onTap: () {if(onTapTakeVideo != null) onTapTakeVideo();},
                      width: 400
                  )
              )
          )
          : Expanded(
              child: Padding(
                  padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
                  child: TrackButton(
                      text: AppLanguage.photoFromCameraRoll,
                      color: AppColors.mainAccent,
                      fontSize: FontSize.large,
                      onTap: () {if(onTapFromCameraRoll != null) onTapFromCameraRoll();},
                      width: 400
                  )
              )
          ),
        sp.Space(spacing: sp.Spacing.xxxlarge)
      ],
    );
  }

  static expandedPDF(BuildContext context, Widget contentBox) =>
    baseDialog(context, useSafeArea: false, contentBox: contentBox);

  static expandImage(BuildContext context, {required String imageUrl, imageSource = MediaSourceType.web,}) {
    baseDialog(
      context,
      contentBox: TappableContainer(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          image: imageUrl.isEmpty? null: DecorationImage(
              image: imageSource == MediaSourceType.asset?
              AssetImage(imageUrl) as ImageProvider:
              imageSource == MediaSourceType.web? NetworkImage(imageUrl):
              FileImage(File(imageUrl))  as ImageProvider,
              fit: BoxFit.cover
          ),
        ),
        onDoubleTap: () => Navigator.pop(context),
      ),
      barrierDismissible: false
    );
  }

  static loadingDialog(BuildContext context, {List<String>? infoMessages, Duration? period}) => 
    baseDialog(
      context, 
      contentBox: SizedBox(
        height: MediaQuery.of(context).size.height * .5, 
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  LoadingIndicator(),
                  sp.Space(),
                  if (infoMessages != null && period != null)
                    _loadingInfoMessages(infoMessages, period),
                ],
              )
      ), 
      barrierDismissible: false
    );

  static _loadingInfoMessages(List<String> infoMessages, Duration period) {
    return DelayedListBuilder(
        period: period,
        builder: (index) => TextDisplay(
              text: infoMessages[min(index, infoMessages.length - 1)],
              fontSize: FontSize.large,
              fontWeight: FontWeight.bold,
              fontColor: FontColor.primary,
            ),
          );
  }

  static optionsDialog(BuildContext context, {required Widget content, double? height}) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54.withOpacity(0),
      builder: (BuildContext context){
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.CARD_ROUNDING),
          ),
          backgroundColor: Colors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * .2),
          clipBehavior: Clip.antiAliasWithSaveLayer,
            child: SizedBox(
                height: height ?? MediaQuery.of(context).size.height * .5,
              child: content,
            )
        );
      }
    );
  }

  static disclaimerPU(BuildContext context, String disclaimer){
    disclaimer.length <= 850 ? AppDialog.titledDialog(context,
      title: AppLanguage.thisProgramHasADisclaimer, 
      titleFontSize: FontSize.xlarge,
      content: Padding(
          padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
          child: Align(
              alignment: Alignment.center,
              child: TextDisplay(
                text: disclaimer,
                fontSize: FontSize.xlarge,
                textAlign: TextAlign.center,
                fontColor: FontColor.primary,
              ))),
      height: _getPopUpHeight(context, disclaimer)
    ) : Navigation.goToFullScreenPU(
      context, 
      header: AppLanguage.thisProgramHasADisclaimer, 
      bodyText: disclaimer,
      buttonText: AppLanguage.ok, 
      bodyFontColor: FontColor.deepBlue,
      bodyFontWeight: FontWeight.normal,
    );
  }

  static DialogPopUpHeight _getPopUpHeight(BuildContext context, String explanation) {
    int textLength = explanation.length;
    if (textLength > 850) return DialogPopUpHeight.almostFull;
    if (textLength > 750) return DialogPopUpHeight.large;
    if (textLength > 650) return DialogPopUpHeight.largeMinus;
    if (textLength > 550) return DialogPopUpHeight.mediumPlus;
    if (textLength > 450) return DialogPopUpHeight.mediumMinus;
    if (textLength > 350) return DialogPopUpHeight.half;
    if (textLength > 250) return DialogPopUpHeight.halfMinus;
    if (textLength > 150) return DialogPopUpHeight.small;
    if (textLength > 75) {
      return DialogPopUpHeight.smallMinus;
    } else {
      return DialogPopUpHeight.extraSmall;
    }
  }

  static Widget titleBar(String title, {FontSize? titleFontSize, EdgeInsets? padding}) {
    return Container(
      // color: AppColors.white,
      padding: padding ?? EdgeInsets.symmetric(vertical: Dimensions.NORMAL_MARGIN),
      child: TextDisplay(
        text: title,
        textAlign: dialogTextAlignment,
        fontSize: titleFontSize ?? FontSize.header,
        fontWeight: dialogFontWeight,
        fontColor: FontColor.deepBlue,
      )
    );
  }

  static double _getHeight(BuildContext context, DialogPopUpHeight height) {
    double screenHeight = MediaQuery.of(context).size.height;
    double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    final modifiers = {
      DialogPopUpHeight.full: 1,
      DialogPopUpHeight.almostFull: .95,
      DialogPopUpHeight.large: .8,
      DialogPopUpHeight.largeMinus: .75,
      DialogPopUpHeight.mediumPlus: .7,
      DialogPopUpHeight.medium: .625,
      DialogPopUpHeight.mediumMinus: .6,
      DialogPopUpHeight.halfPlus: .55, 
      DialogPopUpHeight.half: .5, 
      DialogPopUpHeight.halfMinus: .45,
      DialogPopUpHeight.smallPlus: .37,
      DialogPopUpHeight.small: .3,
      DialogPopUpHeight.smallMinus: .25,
      DialogPopUpHeight.extraSmall: .2,
    };

    var preferredPopUpHeight = modifiers[height]! * screenHeight + keyboardHeight;
    return min(preferredPopUpHeight, screenHeight);
  }
}

class MultiPageSwipeableDialogPages extends StatefulWidget {
  const MultiPageSwipeableDialogPages({
    super.key,
    required this.pages,
    this.showPageCircles = true,
    this.startIndex = 0
  });

  final List<Widget> pages;
  final bool showPageCircles;
  final int startIndex;

  @override
  State<MultiPageSwipeableDialogPages> createState() => _MultiPageSwipeableDialogPagesState();
}

class _MultiPageSwipeableDialogPagesState extends State<MultiPageSwipeableDialogPages> {
  PageController _pageController = PageController();
  int pageIndex = 0;
  
  @override
  void initState() {
    super.initState();
    pageIndex = widget.startIndex;
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pageController.jumpToPage(pageIndex));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView(
            controller: _pageController,
            scrollDirection: Axis.horizontal,
            onPageChanged: (int newIndex) => setState(() => pageIndex = newIndex),
            children: widget.pages,
          )
        ),
        if (widget.showPageCircles) 
          Padding(padding: EdgeInsets.only(bottom: Dimensions.NORMAL_MARGIN), child: PagePositionCircles(numCircles: widget.pages.length, index: pageIndex))
      ]
    );
  }
}
