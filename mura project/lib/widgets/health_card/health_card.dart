
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/health_card.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/health_card/widgets/additional_comments.dart';
import 'package:mura/widgets/health_card/widgets/toggle_questions.dart';
import 'package:mura/widgets/health_card/widgets/top_input_row/top_input_row.dart';
import 'package:mura/widgets/space.dart' hide Axis;
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/health_card/widgets/emergency_contact.dart';

enum HealthOptionButton {
  basics,
  tests,
  parQ,
  immunization,
  allergies,
  history,
  careETs
}

class HealthCardDialogContent extends StatefulWidget {
  const HealthCardDialogContent({
    super.key,
    required this.healthCardUserId,
    this.program,
    this.onSubmit,
    this.alreadyInProgram = false,
    this.showConversionRateTerms = false,
    required this.isUserInProgramLocation,
    required this.currentUserIsHealthCardOwner,
    this.programAuthorLocation,
    this.onClickOptionBox,
    this.activeButtonTitle,
    this.isAdmin = false,
    this.weightController,
    this.heightFirstController,
    this.heightSecondController,
    this.dateOfBirth,
    this.basedInUs,
    this.age,
    this.validateSecondHeight,
    this.healthCard,
    this.saveUserHealthCard,
    this.addCommentsController
  });

  final String healthCardUserId;
  final Program? program;
  final Function(Participant newParticipant)? onSubmit;
  final bool alreadyInProgram;
  final bool showConversionRateTerms;
  final bool isUserInProgramLocation;
  final Map<String, dynamic>? programAuthorLocation;
  final HealthOptionButton? onClickOptionBox;
  final ValueNotifier<String?>? activeButtonTitle;
  final bool isAdmin;
  final TextEditingController? weightController;
  final TextEditingController? heightFirstController;
  final TextEditingController? heightSecondController;
  final DateTime? dateOfBirth;
  final bool? basedInUs;
  final int? age;
  final Function(TextEditingController, bool)? validateSecondHeight;
  final bool? currentUserIsHealthCardOwner;
  final Function(HealthCard value)? saveUserHealthCard;
  final HealthCard? healthCard;
  final TextEditingController? addCommentsController;

  @override
  State<HealthCardDialogContent> createState() => _HealthCardDialogContentState();
}

class _HealthCardDialogContentState extends State<HealthCardDialogContent> {
  final TextEditingController _addCommentsController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightFirstController = TextEditingController();
  final TextEditingController _heightSecondController = TextEditingController();
  UserInfo? _healthCardUserInfo;
  HealthCard? _healthCard;
  DateTime? _dateOfBirth;
  bool _basedInUs = false;
  bool _initialHCDownloadComplete = false;
  bool _initialPartDownloadComplete = false;
  Participant? _participant;
  final FontColor _textColor = FontColor.white;
  late Database database;
  late bool _currentUserIsHealthCardOwner;
  HealthOptionButton? activeHealthOptionButton;
  HealthCard? updatedHealthCard;
  List<dynamic> _checkDeepCards = [];
  List<dynamic> _checkSkyCards = [];

  // add more health option boxes
  Map<String, List<dynamic>> _visiblePreferenceFields = {
    AppLanguage.basics: [],
    AppLanguage.tests: [],
    AppLanguage.careETs: [],
    AppLanguage.parQ: [],
    AppLanguage.allergies: [],
    AppLanguage.history: [],
    AppLanguage.immunization: [],
  };

  // add more 'specific' health option preference fields
  final Map<String, List<String>> _allPreferenceFields = {
    AppLanguage.basics: [AppLanguage.language, AppLanguage.hobby, AppLanguage.bodyMeasurement],
  };

  @override
  void initState() {
    super.initState();
    activeHealthOptionButton = widget.onClickOptionBox;
    updatedHealthCard = widget.healthCard;
  }

  @override
  Widget build(BuildContext context) {
    database = Database(userId: widget.healthCardUserId);
    final currentUserId = UserModel.of(context).userId ;
    _currentUserIsHealthCardOwner = currentUserId == widget.healthCardUserId;
    final isAuthor = widget.program?.author == currentUserId;
    return DatabaseWidget(
      databaseCall: database.downloadUserInfo(userId: widget.healthCardUserId),
      downloadMethod: DownloadMethod.future,
      pageGenerator: (Map<String, dynamic> userInfoMap) {
        if (!_initialHCDownloadComplete && userInfoMap.isNotEmpty) {
          _setHealthCardData(userInfoMap);
        }
        return DatabaseWidget(
          databaseCall: database.downloadProgramParticipant(
            programId: widget.program!.id ?? "",
            participantId: widget.healthCardUserId
          ),
          downloadMethod: DownloadMethod.future,
          pageGenerator: (Map<String, dynamic> participantMap) {
            if (!_initialPartDownloadComplete) {
              _setParticipantData(participantMap);
            }
            return _mainContent(isAuthor);
          }
        );
      }
    );
  }

  Widget _mainContent(isAuthor) => 
    Expanded(child: Scaffold(
      backgroundColor: AppColors.transparent,
      resizeToAvoidBottomInset: true,
      body: Builder(
        builder: (BuildContext context) {
          return Column(
            children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                child: SingleChildScrollView(child: _body(isAuthor)),
              ),
            ),
            if(widget.isAdmin)
              Padding(
                padding: EdgeInsets.only(bottom: Dimensions.SLIM_MARGIN),
                child: HealthCardEmergencyContact(
                  program: widget.program,
                  emergencyContact: _healthCard!.emergencyContact,
                  healthCardUserInfo: _healthCardUserInfo,
                  currentUserIsHealthCardOwner: _currentUserIsHealthCardOwner,
                  onSelect: _saveEmergencyContact,
                  isAuthor: isAuthor,
                ),
              ),
             (widget.isAdmin && (_checkDeepCards.isNotEmpty || _checkSkyCards.isNotEmpty))
             ? _healthCardOptions() 
             : !widget.isAdmin
             ? _healthCardOptions() 
             : SizedBox.shrink()
            ],
          );
        } 
      )
    ));

  Widget _body(isAuthor) => 
    Column(
      children: [
        if (widget.alreadyInProgram) Space(),
        if(activeHealthOptionButton == HealthOptionButton.basics)
          ...[
            HealthCardTopInputRow(
            dateOfBirth: widget.dateOfBirth ?? _dateOfBirth,
            age: widget.age ?? _dateOfBirth?.convertToAge,
            basedInUs: widget.basedInUs ?? _basedInUs,
            weightController: widget.weightController ?? _weightController,
            heightFirstController: widget.heightFirstController ?? _heightFirstController,
            heightSecondController: widget.heightSecondController ?? _heightSecondController,
            validateSecondHeight: widget.validateSecondHeight ?? (TextEditingController conroller, bool value) {},
            currentUserIsHealthCardOwner: _currentUserIsHealthCardOwner
          ),
          Space(spacing: Spacing.normal),
          ..._allPreferenceFields[AppLanguage.basics]!.map((field) {
            final isVisible = isFieldVisible(AppLanguage.basics, field);
            return ListBody(
              children: [
                if(widget.isAdmin && isVisible)
                  AppMethods.displayHealthCardPreferences(
                  onTap: () {},
                  text: field,
                  isVisible: isVisible
                ),
                if(!widget.isAdmin)
                  AppMethods.displayHealthCardPreferences(
                    onTap: () => toggleVisibility(
                      AppLanguage.basics,
                      field 
                      ),
                    text: field,
                    isVisible: isVisible
                  ),
                Space(spacing: Spacing.normal)
              ],
            );
          }),
          ],
        if (widget.alreadyInProgram) Space(),
        if(activeHealthOptionButton == HealthOptionButton.parQ)
          HealthCardToggleQuestions(
            isDisabled: isAuthor && updatedHealthCard?.emergencyContact == null,
            healthCard: updatedHealthCard ?? _healthCard as HealthCard,
            onChangeHealthCard: (HealthCard updatedHealthCards) {
              setState(() {
                updatedHealthCard = updatedHealthCards;
              });
              
              if (widget.alreadyInProgram && widget.currentUserIsHealthCardOwner != null) {
                widget.saveUserHealthCard?.call(updatedHealthCards);
              }
            },
            fontColor: _textColor,
            alreadyInProgram: widget.alreadyInProgram,
            currentUserIsHealthCardOwner: widget.currentUserIsHealthCardOwner ?? _currentUserIsHealthCardOwner
          ),
        if (widget.alreadyInProgram) Space(),
        if(activeHealthOptionButton == HealthOptionButton.parQ)
          HealthCardAdditionalComments(
            controller: widget.addCommentsController ?? _addCommentsController,
            fontColor: _textColor,
            currentUserIsHealthCardOwner: widget.currentUserIsHealthCardOwner ?? _currentUserIsHealthCardOwner
          ),
        Space(spacing: widget.alreadyInProgram ? Spacing.large : Spacing.normal),
      ]
    );    

  // to update ec from ET's pov
  void _saveEmergencyContact(String? emergencyContact) {
    if (_healthCard != null) {
      _healthCard!.emergencyContact = emergencyContact;
      database.updateUserHealthCard(healthCardUserId: _healthCardUserInfo!.userId, healthCardUpdate: _healthCard!.toMap());
    }
  }

  void _setHealthCardData(Map<String, dynamic> userInfoMap) {
    UserInfo userInfo = UserInfo.fromMap(userInfoMap);
    _healthCardUserInfo = userInfo;
    _healthCard = userInfo.healthCard;
    _dateOfBirth = userInfo.dateOfBirth;
    _basedInUs = userInfo.basedInUS;

    if(_healthCard?.basicsVisibleFields != null) {
      _visiblePreferenceFields = {
        AppLanguage.basics: userInfo.healthCard!.basicsVisibleFields as List<dynamic>
      };
    }
    if (_healthCard?.weight != null) {
      _weightController.text = _healthCard!.weight.toString();
    }    
    if (_healthCard?.deepHealthCards != null) {
      _checkDeepCards = _healthCard!.deepHealthCards as List<dynamic>;
    }
    if (_healthCard?.heightFirstPortion(basedInUs: _basedInUs) != null) {
      _heightFirstController.text = _healthCard!.heightFirstPortion(basedInUs: _basedInUs).toString();
    }
    if (_healthCard?.heightSecondPortion(basedInUs: _basedInUs) != null) {
      _heightSecondController.text = _healthCard!.heightSecondPortion(basedInUs: _basedInUs).toString();
    }
    _initialHCDownloadComplete = true;
  }

  void _setParticipantData(Map<String, dynamic> participantMap) {
    _participant = participantMap.isNotEmpty ? Participant.fromMap(participantMap) 
      : Participant(userId: widget.healthCardUserId);
    if (_participant?.healthCardAddComments != null && _participant?.skyHealthCards != null) {
      _addCommentsController.text = _participant!.healthCardAddComments!;
      _checkSkyCards = _participant!.skyHealthCards as List<dynamic>;
    }
    _initialPartDownloadComplete = true;
  }

  bool isFieldVisible (String boxTitle, String field) {
    return _visiblePreferenceFields[boxTitle]?.contains(field) ?? false;
  }

  void toggleVisibility(String boxTitle, String field) {
    List<dynamic> updatedPreferences = [];
    final basicsVisibleFields = _healthCard!.basicsVisibleFields ?? [];
    setState(() {
      if (isFieldVisible(boxTitle, field)) {
        basicsVisibleFields.remove(field);
        updatedPreferences = basicsVisibleFields;
      } else {
        basicsVisibleFields.add(field);
        updatedPreferences = basicsVisibleFields;
      }
    });

    if (boxTitle == AppLanguage.basics) {
      widget.saveUserHealthCard!(
        _healthCard!.copyWith(
          basicsVisibleFields: updatedPreferences
        )
      );
      return;
    }
  }

  Widget _healthCardOptions () {
    final buttons = <Widget>[];

    void addOptionButton (bool showButton, Widget button) {
      if (showButton) {
        if (buttons.isNotEmpty) buttons.add(Space(spacing: Spacing.large));
        buttons.add(button);
      }
    }

    addOptionButton(
      widget.isAdmin ? (_checkDeepCards.contains(AppLanguage.basics) || _checkSkyCards.contains(AppLanguage.basics)) : true , 
      _buildOptionButton(AppLanguage.basics, HealthOptionButton.basics)
    );
    
    addOptionButton(
      widget.isAdmin ? (_checkDeepCards.contains(AppLanguage.tests) || _checkSkyCards.contains(AppLanguage.tests)) : true, 
      _buildOptionButton(AppLanguage.tests, HealthOptionButton.tests)
    );
    
    addOptionButton(
      widget.isAdmin ? (_checkDeepCards.contains(AppLanguage.careETs) || _checkSkyCards.contains(AppLanguage.careETs)) : true, 
      _buildOptionButton(AppLanguage.careETs, HealthOptionButton.careETs)
    );
    
    addOptionButton(
     widget.isAdmin ? ( _checkDeepCards.contains(AppLanguage.parQ) || _checkSkyCards.contains(AppLanguage.parQ)) : true, 
      _buildOptionButton(AppLanguage.parQ, HealthOptionButton.parQ)
    );
    
    addOptionButton(
      widget.isAdmin ? (_checkDeepCards.contains(AppLanguage.immunization) || _checkSkyCards.contains(AppLanguage.immunization)) : true, 
      _buildOptionButton(AppLanguage.immunization, HealthOptionButton.immunization)
    );
    
    addOptionButton(
      widget.isAdmin ? (_checkDeepCards.contains(AppLanguage.allergies) || _checkSkyCards.contains(AppLanguage.allergies)) : true, 
      _buildOptionButton(AppLanguage.allergies, HealthOptionButton.allergies)
    );
    
    addOptionButton(
      widget.isAdmin ? (_checkDeepCards.contains(AppLanguage.history) || _checkSkyCards.contains(AppLanguage.history)) : true, 
      _buildOptionButton(AppLanguage.history, HealthOptionButton.history)
    );

    return SizedBox(
      height: Dimensions.XXXLARGE_SPACE,
      width: double.infinity,
      child: GlassContainer(
        border: Border.all(color: AppColors.transparent, width: 0),
        rounding: BorderRadius.zero,
        child: Padding(
          padding: EdgeInsets.only(left: Dimensions.NORMAL_SPACE),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: buttons),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton (String buttonTitle, HealthOptionButton buttonType) {
    final isActive = activeHealthOptionButton == buttonType;
    return GestureDetector(
      onTap: () {
        widget.activeButtonTitle?.value = buttonTitle;
        setState(() {
          activeHealthOptionButton = buttonType;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.THICK_BORDER_WIDTH, 
          vertical: Dimensions.XSMALL_SPACE
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isActive
            ? AppColors.deepBlue
            : AppColors.transparent
          )
        ),
        child: TextDisplay(
          text: buttonTitle,
          fontSize: FontSize.large,
          fontWeight: FontWeight.bold,
          fontColor: isActive
          ? FontColor.deepBlue
          : FontColor.white,
          ),
      ),
    );
  } 
}