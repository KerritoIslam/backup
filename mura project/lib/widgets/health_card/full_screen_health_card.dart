import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/health_card.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/health_card/widgets/emergency_contact.dart';
import 'package:mura/widgets/health_card/widgets/waic_question.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/widgets/health_card/widgets/conversion_rate_terms.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/glass_container.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/basics_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/immunization_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/parQ_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/allergies_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/history_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/care_ets_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/tests_hc.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/widgets/health_option_box.dart';
import 'package:mura/widgets/sliding_pop_ups.dart';
import 'package:mura/widgets/health_card/widgets/health_card_options/search_and_update_health_options.dart';
import 'package:mura/widgets/health_card/model/health_card_data.dart';

import '../buttons.dart';

class FullScreenHealthCardContent extends StatefulWidget{
  const FullScreenHealthCardContent({
    super.key,
    required this.healthCardUserId,
    this.program,
    this.onSubmit,
    this.alreadyInProgram = false,
    this.showConversionRateTerms = false,
    required this.isUserInProgramLocation,
    this.programAuthorLocation,
    required this.priceText
  });

  final String healthCardUserId;
  final Program? program;
  final Function(Participant newParticipant)? onSubmit;
  final bool alreadyInProgram;
  final bool showConversionRateTerms;
  final bool isUserInProgramLocation;
  final Map<String, dynamic>? programAuthorLocation;
  final String priceText;

  @override
  State<FullScreenHealthCardContent> createState() => _FullScreenHealthCardContentState();
}

class _FullScreenHealthCardContentState extends State<FullScreenHealthCardContent> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightFirstController = TextEditingController();
  final TextEditingController _heightSecondController = TextEditingController();
  final TextEditingController _addCommentsController = TextEditingController();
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
  double iconSize = kToolbarHeight * 0.65;
  bool waicChecked = false;
  bool crtChecked = false;

  // to create healthcard option boxes
  final int crossAxisCount = 3;
  final double crossAxisSpacing = 12;
  final double mainAxisSpacing = 12;
  final double childAspectRatio = 1.2;

  @override
  void dispose() {
    _weightController.dispose();
    _heightFirstController.dispose();
    _heightSecondController.dispose();
    _addCommentsController.dispose();
    super.dispose();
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

  Widget _mainContent(bool isAuthor) => 
    Expanded(child: Scaffold(
      backgroundColor: AppColors.transparent,
      resizeToAvoidBottomInset: true,
      body: Builder(
        builder: (BuildContext context) => 
          GlassContainer(
            rounding: BorderRadius.zero,
            height: MediaQuery.of(context).size.height,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Opacity(
                        opacity: 0,
                      child: _header,
                      ),
                      Space(),
                      _body(isAuthor),
                      Opacity(
                        opacity: 0,
                        child:  _healthCardBottomContent(isAuthor)
                      ),
                      Space(),
                    ]
                  )
                ),
              _header,
                Positioned(
                  bottom: -Dimensions.NORMAL_FONT,
                  left: 0,
                  right: 0,
                  child: _healthCardBottomContent(isAuthor)
                )
              ],
            ),
          )
      )
  ));

  Widget get _header {
    return GlassContainer(
      border: Border.all(color: AppColors.transparent),
      width: double.infinity,
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(top: Dimensions.XXXLARGE_SPACE),
            child: IconButton(
              icon: Icon(Icons.arrow_back_rounded,
              color: AppColors.appbarIcons, size: iconSize),
              onPressed: () {
                Navigator.pop(context);
              }),
          ),
          SafeArea(
            child: AppDialog.titleBar(
              AppLanguage.healthCard,
              titleFontSize: FontSize.xlarge,
              padding: EdgeInsets.only(left: Dimensions.XXXXLARGE_SPACE)
            ),
          )
        ],
      ),
    );
  }

  Widget _body(bool isAuthor) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
      child: ListBody(
        children: [
          if (widget.alreadyInProgram) Space(),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                fontFamily: FontFamily.primary.name,
                fontSize: FontSize.normal.fontSize,
                color: AppColors.white,
                fontWeight: FontWeight.normal,
                overflow: TextOverflow.fade
              ),
              children: [
                AppMethods.formatTextColor(
                  text: AppLanguage.healthCardNoteDoubleTapAction, 
                  fontWeight: FontWeight.bold,
                  color: AppColors.white
                ),
                TextSpan(
                  text: AppLanguage.healthCardNoteDoubleTapDescription
                ),
                AppMethods.formatTextColor(
                  text: AppLanguage.healthCardNoteSingleTapAction, 
                  fontWeight: FontWeight.bold,
                  color: AppColors.white
                ),
                TextSpan(
                  text: AppLanguage.healthCardNoteSingleTapDescription
                ),
                AppMethods.formatTextColor(
                  text: AppLanguage.healthCardNoteNoFill, 
                  fontWeight: FontWeight.bold,
                  color: AppColors.white
                ),
                TextSpan(
                  text: AppLanguage.healthCardNoteNoFillDescription
                ),
              ]
            )
          ),
          Space(spacing: Spacing.normal),
          GridView.count(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            shrinkWrap:true,
            padding: EdgeInsets.zero,
            childAspectRatio: childAspectRatio,
            physics: NeverScrollableScrollPhysics(),
            children: [
              HealthOptionBox(
                boxText: '', 
                onButtonPressed: () {
                  SlidingPopUp.baseSlidingPopUp(
                    context, 
                    Expanded(
                      child: SearchAndUpdateHealthOptions()
                    ), 
                    SlidingPopUpHeight.almostFull,
                  );
                }, 
                showPencil: false, 
                showDisc: false,
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
              ),
              HealthCardBoxBasics(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                alreadyInProgram: widget.alreadyInProgram,
                healthData: _healthData
                ),
              HealthCardBoxCareET(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
                alreadyInProgram: widget.alreadyInProgram,
                ),
              HealthCardBoxParQ(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
                alreadyInProgram: widget.alreadyInProgram
                ),
              HealthCardBoxImmunization(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
                alreadyInProgram: widget.alreadyInProgram
                ),
              HealthCardBoxAllergies(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
                alreadyInProgram: widget.alreadyInProgram
                ),
              HealthCardBoxHistory(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
                alreadyInProgram: widget.alreadyInProgram
                ),
              HealthCardBoxTest(
                healthCardUserId: widget.healthCardUserId,
                program: widget.program,
                healthData: _healthData,
                alreadyInProgram: widget.alreadyInProgram
                ),
            ],
          ),
          if (widget.alreadyInProgram) Space(),
        ]
      ),
    ); 
  }

  Widget _healthCardBottomContent(bool isAuthor) {
    return SizedBox(
      height: Dimensions.LARGE_SIZED_BOX_HEIGHT,
      child: GlassContainer(
        border: Border.all(color: AppColors.transparent, width: 0),
        rounding: BorderRadius.zero,
        child: Column(
          children: [
            if(widget.alreadyInProgram) Spacer(),
            HealthCardEmergencyContact(
                program: widget.program,
                emergencyContact: _healthCard!.emergencyContact,
                healthCardUserInfo: _healthCardUserInfo,
                currentUserIsHealthCardOwner: _currentUserIsHealthCardOwner,
                onSelect: _saveEmergencyContact,
                isAuthor: true,
              ),
            Space(spacing: Spacing.normal),
            Space(spacing: Spacing.small),
            Row(
              children: [
                Space(),
                if(!widget.alreadyInProgram)
                  HealthCardWAICQuestion(
                    fontColor: _textColor,
                    waicTermsAccepted: _participant?.healthCardWAICChecked ?? false,
                    onWaicTermsChange: (){
                      if (_participant != null) {
                        setState(() {
                          _participant!.healthCardWAICChecked = !_participant!.healthCardWAICChecked;
                          waicChecked = !waicChecked;
                        });
                      }
                      
                      if(widget.isUserInProgramLocation == true) {
                        setState(() => crtChecked = !crtChecked);
                      }
                    },
                  ),
              Space(),
              if(!widget.showConversionRateTerms && !widget.alreadyInProgram && !widget.isUserInProgramLocation)
                HealthCardConversionRateTerms(
                  fontColor: _textColor,
                  programAuthorLocation: widget.programAuthorLocation,
                  conversionTermAccepted: _participant?.healthCardConversionRateChecked ?? false,
                  onConversionTermChange: (){
                    if (_participant != null) {
                      setState(() {
                        _participant!.healthCardConversionRateChecked = !_participant!.healthCardConversionRateChecked;
                        crtChecked = !crtChecked;
                      });
                    }
                  },
                  program: widget.program!,
                ),
              ],
            ),
            if (!widget.alreadyInProgram) Space(spacing: Spacing.large),
            if(!widget.alreadyInProgram)
              BaseButton(
                text: (waicChecked && crtChecked) ? AppLanguage.joinProgram: widget.priceText,
                color: _validateForm() == null ? AppColors.tertiaryAccent : AppColors.programDenied,
                fontColor: FontColor.white,
                width: double.infinity,
                rounding: BorderRadius.zero,
                onTap: () {
                  _validateForm() == null 
                    ? _onSubmit()
                    : AppMethods.showToast(context, message: _validateForm()!);
                }
              ),
          ]
        ),
      ),
    );
  }

  // create health card data model to and pass to heath data model,
  // this way we only have to pass one object to each health card option box
  BasicsData get _basics => BasicsData(
    age: _age ?? 0,
    basedInUs: _basedInUs,
    weightController: _weightController,
    heightFirstController: _heightFirstController,
    heightSecondController: _heightSecondController,
    dateOfBirth: _dateOfBirth ?? DateTime.now(),
    validateSecondHeight: _validateSecondHeight,
  );

  ParQData get _parQ => ParQData(
    addCommentsController: _addCommentsController,
  );

  HealthData get _healthData => HealthData(
    basicsData:_basics,
    parqData: _parQ,
    currentUserIsHealthCardOwner: _currentUserIsHealthCardOwner,
    saveUserHealthCard: (value) => _saveUserHealthCard(healthCardValue: value),
    saveParticipantInfo: (value) => _updateParticipantInfo(skyCardValue: value),
    participant: _participant ?? Participant(userId: widget.healthCardUserId),
    healthCard: _healthCard ?? HealthCard()
  );

  void _saveEmergencyContact(String? emergencyContact) {
    if (_healthCard != null) {
      _healthCard!.emergencyContact = emergencyContact;
      _saveUserHealthCard(healthCardValue: null);
    }
  }

  void _setHealthCardData(Map<String, dynamic> userInfoMap) {
    UserInfo userInfo = UserInfo.fromMap(userInfoMap);
    _healthCardUserInfo = userInfo;
    _dateOfBirth = userInfo.dateOfBirth;
    _basedInUs = userInfo.basedInUS;
    _healthCard = userInfo.healthCard;
    if (_healthCard?.weight != null) {
      _weightController.text = _healthCard!.weight.toString();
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
    if (_participant?.healthCardAddComments != null) {
      _addCommentsController.text = _participant!.healthCardAddComments!;
    }
    _initialPartDownloadComplete = true;
  }

  String? _validateForm() {
    if (_heightSecondController.text.isNotEmpty && _validateSecondHeight(_heightSecondController, _basedInUs) != null) {
      return AppLanguage.healthCardHeightWarning;
    }
    if (_participant == null || !_participant!.healthCardWAICChecked) {
      return AppLanguage.healthCardWAICWarning;
    }
    if(_healthCard == null || _healthCard!.emergencyContact == null || _healthCard!.emergencyContact!.isEmpty){
      return AppLanguage.healthCardEmergencyContactWarning;
    }
    if (_participant == null || (widget.isUserInProgramLocation != true && !_participant!.healthCardConversionRateChecked)) {
      return AppLanguage.healthCardConversionRateWarning;
    }
    return null;
    // Emergency Contact validation 
  }

  void _onSubmit() {
    _saveUserHealthCard();
    _saveParticipantInfo();
  }

   void _saveUserHealthCard({
    HealthCard? healthCardValue
    }) {
    if(healthCardValue != null) {
      setState(() => _healthCard = healthCardValue);
      database.updateUserHealthCard(healthCardUserId: _healthCardUserInfo!.userId, healthCardUpdate: healthCardValue.toMap());
      return;
    }

    if (_healthCardUserInfo != null && _healthCard != null) {
      _healthCard!.weight = double.tryParse(_weightController.text);
      // Height is always stored as smaller unit
      _healthCard!.height = _heightForUpload;
      database.updateUserHealthCard(healthCardUserId: _healthCardUserInfo!.userId, healthCardUpdate: _healthCard!.toMap());
    }
  }

  // this is to prevent the sudden trigger to add participant when sky is-
  // selected on option box
  void _updateParticipantInfo({List<dynamic>? skyCardValue }) {
    if(skyCardValue != null && skyCardValue.isNotEmpty) {
      _participant!.skyHealthCards = skyCardValue;
    }
  }

  void _saveParticipantInfo() {
    if (_participant != null) {
      _participant!.healthCardAddComments = _addCommentsController.text;
     _updateParticipantInfo();
      widget.onSubmit?.call(_participant!);
    }
  }

  int? get _age => _dateOfBirth?.convertToAge;

  int? get _heightForUpload {
    int? firstNum = !_basedInUs ? null : int.tryParse(_heightFirstController.text); 
    int? secondNum = int.tryParse(_heightSecondController.text); 
    if (firstNum != null) {
      firstNum *= _basedInUs ? 12 : 100;
    }
    if (firstNum != null && secondNum != null) {
      return firstNum + secondNum;
    } else {
      return firstNum ?? secondNum;
    }
  }

  String? _validateSecondHeight(TextEditingController controller, bool basedInUs) {
    String secondHeightValue = controller.text;
    if (secondHeightValue.isNotEmpty) {
      int secondHeightInt = int.parse(secondHeightValue);
      if (secondHeightInt > 12 && basedInUs) {
        return AppLanguage.invalidSecondHeightValueError;
      }
    }
    return null;
  } 
}
