import 'package:flutter/material.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/utils/triangle_clipper.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/health_card/health_card.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/health_card/model/health_card_data.dart';
import 'package:mura/controllers/firebase/database.dart';

enum BoxState { defaultState, tapped, doubleTap }

class HealthOptionBox extends StatefulWidget {
  const HealthOptionBox({
    super.key,
    required this.boxText,
    required this.onButtonPressed,
    required this.showPencil,
    required this.showDisc,
    required this.healthCardUserId,
    required this.program,
    this.alreadyInProgram = false,
    this.selectedOptionBox,
    this.title,
    this.fontSize = FontSize.normal,
    required this.healthData,
   
  });
  final String boxText;
  final Function()? onButtonPressed;
  final bool showPencil;
  final bool showDisc;
  final FontSize fontSize;
  final String healthCardUserId;
  final Program? program;
  final bool alreadyInProgram;
  final HealthOptionButton? selectedOptionBox;
  final String? title;
  final HealthData healthData;

  @override
  State<HealthOptionBox> createState() => _HealthOptionState();
}

class _HealthOptionState extends State<HealthOptionBox> {
  BoxState _boxState = BoxState.defaultState;
  HealthOptionButton? selectedBox;
  ValueNotifier<String?> activeButtonTitle = ValueNotifier<String?>(null);
  bool isSkySelected = false;
 
  @override
  Widget build(BuildContext context) {
  final database = Database(userId: widget.healthCardUserId);
  final bool checkEmptyBox = widget.boxText.isEmpty && (_boxState == BoxState.tapped || _boxState == BoxState.doubleTap);
    return InkWell(
      onTap: () {
        final skyCards = widget.healthData.participant.skyHealthCards ?? [];
        List<dynamic> updatedSkyCard = [];
        if(widget.boxText.isNotEmpty && !widget.alreadyInProgram) {
          if(skyCards.contains(widget.boxText)) {
            skyCards.remove(widget.boxText);
            updatedSkyCard = skyCards;
          } else {
            updatedSkyCard = [
              ...skyCards,
              widget.boxText
            ];
          }
          setState(() => isSkySelected = !isSkySelected);
          _checkBoxExits(database: database, boxText: widget.boxText, isSky: true, isDeep: false);
          widget.healthData.saveParticipantInfo(updatedSkyCard);
        } else if(widget.boxText.isNotEmpty && widget.alreadyInProgram) {
            final participant = widget.healthData.participant;
            if(!skyCards.contains(widget.boxText)) {
                updatedSkyCard = [
                  ...skyCards,
                  widget.boxText
                ];
                participant.skyHealthCards = updatedSkyCard;
                setState(() => isSkySelected = !isSkySelected);
            } else {
              updatedSkyCard = skyCards
              .where((card) => card != widget.boxText)
              .toList();
              participant.skyHealthCards = updatedSkyCard;
              setState(() => isSkySelected = false);
            }
            _checkBoxExits(database: database, boxText: widget.boxText, isSky: true, isDeep: false);
            database.updateProgramParticipant(programId: widget.program!.id!, participantMap: participant.toMap());
        }
        handleBoxOnTap();
        widget.onButtonPressed!();
      },
      onDoubleTap: () {
        if (widget.boxText.isEmpty) {
          return;
        } 
        if (widget.boxText.isNotEmpty) {
          List<dynamic> updatedDeepCard = [];
          final deepCards = widget.healthData.healthCard.deepHealthCards ?? [];

          // save selected health option data on double tap
          if (!deepCards.contains(widget.boxText)) {
            updatedDeepCard = [
              ...deepCards,
              widget.boxText
            ];
            if (!widget.alreadyInProgram) {
              widget.healthData.participant.skyHealthCards?.remove(widget.boxText);
            }
          } else {
            updatedDeepCard = deepCards
            .where((card) => card != widget.boxText)
            .toList();
          }
          _checkBoxExits(database: database, boxText: widget.boxText, isSky: false, isDeep: true);
          widget.healthData.saveUserHealthCard(
            widget.healthData.healthCard.copyWith(
              deepHealthCards: updatedDeepCard
            )
          );
        }
        setState(() => isSkySelected = false);
        handleBoxOnDoubleTap();
      },
       child: Container (
        decoration: BoxDecoration(
          color: checkEmptyBox ? null : _getBackgroundColor(),
          borderRadius: BorderRadius.circular(Dimensions.NORMAL_SPACE_PLUS),
        ),
        child: Padding(
          padding: EdgeInsets.all(Dimensions.SMALL_SPACE),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.white,
                width: Dimensions.SMALL_SPACE
              ),
              borderRadius: BorderRadius.circular(Dimensions.NORMAL_FONT),
            ),
            child: checkEmptyBox 
            ? Container(
              decoration: BoxDecoration(
                color: AppColors.transparent,
                borderRadius: BorderRadius.circular(Dimensions.NORMAL_SPACE),
              )
            )
            : Stack(
                alignment: Alignment.center,
                children: [
                Center(
                  child: TextDisplay(
                    text: widget.boxText,
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.bold,
                    fontColor: _getTextColor(),
                  ),
                ),
                if(widget.showPencil)
                  Positioned(
                    left: Dimensions.PENCIL_LEFT_MARGIN,
                    bottom: 0,
                    right: 0,
                    child: ClipPath(
                      clipper: TriangleClipper(),
                      child: InkWell(
                        onTap: () {
                          setState(()  {
                            selectedBox = widget.selectedOptionBox;
                          });
                          SlidingPopUp.slidingPopUpBottom(
                            context, 
                            titleWidget: ValueListenableBuilder(
                              valueListenable: activeButtonTitle, 
                              builder: (context, activeTitle, child) {
                                return TextDisplay(
                                  text: activeButtonTitle.value != null ? activeButtonTitle.value! : widget.title!,
                                  fontWeight: FontWeight.bold,
                                  fontSize: FontSize.xlargeplus,
                                  fontColor: FontColor.darkest
                                );
                              }
                            ), 
                            height: SlidingPopUpHeight.almostFull,
                            child: HealthCardDialogContent(
                              healthCardUserId: widget.healthCardUserId, 
                              isUserInProgramLocation: false,
                              program: widget.program,
                              alreadyInProgram: widget.alreadyInProgram,
                              onClickOptionBox: selectedBox,
                              activeButtonTitle: activeButtonTitle,
                              age: widget.healthData.basicsData.age,
                              basedInUs: widget.healthData.basicsData.basedInUs,
                              weightController: widget.healthData.basicsData.weightController,
                              heightFirstController: widget.healthData.basicsData.heightFirstController,
                              heightSecondController: widget.healthData.basicsData.heightSecondController,
                              dateOfBirth: widget.healthData.basicsData.dateOfBirth,
                              validateSecondHeight: widget.healthData.basicsData.validateSecondHeight,
                              saveUserHealthCard: (value) {
                                widget.healthData.saveUserHealthCard(value);
                              },
                              healthCard: widget.healthData.healthCard,
                              addCommentsController: widget.healthData.parqData.addCommentsController,
                              currentUserIsHealthCardOwner: widget.healthData.currentUserIsHealthCardOwner,
                            ),
                          );
                        },
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: Dimensions.NORMAL_ICON_SIZE,
                              height: Dimensions.MEDIUM_SMALL_ICON_SIZE,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                              ),
                            ),
                            Icon(
                            size: Dimensions.XLARGE_FONT,
                            Icons.create_sharp,
                            color: isSkySelected ? AppColors.blue : AppColors.deepBlue,
                            ),
                          ],
                        ),
                      )
                    ),
                  ),
              ]
            ),
          ),
        ),
      ),
    );
  }

  void _checkBoxExits ({ 
    required Database database, 
    required String boxText, 
    required bool isSky, 
    required bool isDeep
  }
  ) {
    final currentSkyCard = [...widget.healthData.participant.skyHealthCards ?? []];
    final currentDeepCard = [...widget.healthData.healthCard.deepHealthCards ?? []];
    final participant = widget.healthData.participant;

    if(isDeep) {
      if(currentSkyCard.contains(widget.boxText)) {
        currentSkyCard.remove(widget.boxText);
        participant.skyHealthCards = currentSkyCard;
        database.updateProgramParticipant(programId: widget.program!.id!, participantMap: participant.toMap());
      }
    }

    if(isSky) {
      if (currentDeepCard.contains(widget.boxText)) {
        currentDeepCard.remove(widget.boxText);
        widget.healthData.saveUserHealthCard(
          widget.healthData.healthCard.copyWith(
            deepHealthCards: currentDeepCard
          )
        );
      }
    }
  }
  
  Color _getBackgroundColor() {
    final checkDeepCards = widget.healthData.healthCard.deepHealthCards ?? [];
    final checkSkyCards = widget.healthData.participant.skyHealthCards ?? [];
    if(checkDeepCards.contains(widget.boxText)){
      return AppColors.deepBlue;
    } else if (checkSkyCards.contains(widget.boxText) || isSkySelected) {
        return AppColors.blue;
    } else {
        return AppColors.transparent;
    }
  }

  FontColor _getTextColor() {
    final checkDeepCards = widget.healthData.healthCard.deepHealthCards ?? [];
    final checkSkyCards = widget.healthData.participant.skyHealthCards ?? [];
    if(checkDeepCards.contains(widget.boxText)){
      return FontColor.white;
    } else if (checkSkyCards.contains(widget.boxText) || isSkySelected) {
        setState(() => isSkySelected = true);
        return FontColor.white;
    } else {
        return FontColor.deepBlue;
    }
  }

  void handleBoxOnTap() {
    final checkSkyCards = widget.healthData.participant.skyHealthCards ?? [];
    setState(() {
      if (checkSkyCards.contains(widget.boxText)) {
        _boxState = BoxState.tapped;
      } else if (_boxState == BoxState.tapped) {
        _boxState = BoxState.defaultState;
      } else if (_boxState == BoxState.doubleTap) {
        _boxState = BoxState.tapped;
      }
    });
  }

  void handleBoxOnDoubleTap() {
    final checkDeepCards = widget.healthData.healthCard.deepHealthCards!;
    setState(() {
      if (checkDeepCards.contains(widget.boxText)) {
        _boxState = BoxState.doubleTap;
      } else if (_boxState == BoxState.doubleTap) {
        _boxState = BoxState.defaultState;
      } else if (_boxState == BoxState.defaultState) {
        _boxState = BoxState.doubleTap
        ;
      }
    });
  }
}