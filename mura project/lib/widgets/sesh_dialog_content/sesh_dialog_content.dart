import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/controllers/firebase/user_authentication.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/screens/seek/functions/update_link_text.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/screens/seek/functions/sesh_dialog_validate.dart';
import 'package:mura/screens/seek/widgets/recurrence.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/event_fields.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/fundraiser_fields.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/location_row.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/intensity_sex_row.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/sesh_type_row.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/time_row.dart';
import 'package:mura/widgets/sesh_dialog_content/widgets/welcome_message_input.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../objects/sesh_program.dart';
import 'widgets/regular_sesh_fields.dart';
import '../../screens/seek/widgets/title_avatar_row.dart';

enum SeshType { regular, event, fundraiser }

class SeshDialogContent extends StatefulWidget {
  const SeshDialogContent(
    this.sesh, {super.key, 
    this.saveTempData,
    this.onDone,
    this.isEdit = false,
  });
  final Sesh sesh;
  final bool isEdit;
  final Function(Sesh)? saveTempData;
  final Future<void> Function(Sesh)? onDone;

  @override
  State<SeshDialogContent> createState() => _SeshDialogContentState();
}

class _SeshDialogContentState extends State<SeshDialogContent> {
  bool changedImage = false;
  late bool isBusiness;
  final double _iconSize = 30;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  late String userId;
  late Sesh _sesh;
  late final TextEditingController linkTextEditingController;
  late final TextEditingController passwordController;
  DateTime? startDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  bool showSeshOgaMessage = true;
  String programName = "";
  String link = "";
  String originalLink = "";

  @override
  initState() {
    _sesh = Sesh.fromMap(widget.sesh.toMap());
    passwordController = TextEditingController();
    linkTextEditingController = TextEditingController();
    startDate = widget.sesh.startTime;
    if (widget.sesh.startTime != null) {
      startTime = TimeOfDay(
          hour: widget.sesh.startTime!.hour,
          minute: widget.sesh.startTime!.minute);
    }
    if (widget.sesh.endTime != null) {
      endTime = TimeOfDay(
          hour: widget.sesh.endTime!.hour,
          minute: widget.sesh.endTime!.minute);
    }
    AppPreferences.getShowSeshOgaMessage().then((bool remindNoMore) =>
        setState(() => showSeshOgaMessage = !remindNoMore));
    super.initState();
  }

  @override
  void dispose() {
    linkTextEditingController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userModel = UserModel.of(context);
    userId = userModel.userId;
    isBusiness = userModel.accountType == UserType.business;
    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: Padding(
          padding: EdgeInsets.only(
            left: Dimensions.XLARGE_MARGIN,
            right: Dimensions.XLARGE_MARGIN,
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                      child: SingleChildScrollView(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                        sp.Space(
                          customHeight: Dimensions.XLARGE_MARGIN,
                        ),
                        _titleAvatarRow,
                        sp.Space(
                          spacing: sp.Spacing.xsmall,
                        ),
                        _intensitySexRow,
                        sp.Space(
                          spacing: sp.Spacing.xsmall,
                        ),
                        _locationRow,
                        sp.Space(
                          spacing: sp.Spacing.xsmall,
                        ),
                        if (!_sesh.isRecurring) _timeRow,
                        sp.Space(
                          spacing: sp.Spacing.xsmall,
                        ),
                        if (isBusiness) _seshTypeRow,
                        if (!isBusiness || _isRegular) _regularSeshFields,
                        if (_isEvent) _eventFields,
                        if (_isFundraiser) _fundraiserFields,
                        sp.Space(
                          customHeight: 80,
                        )
                      ]))),
                ],
              ),
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: BaseButton(
                    text: AppLanguage.publish, onTap: () => _saveButtonOnTap()),
              )
            ],
          )),
    );
  }

  Widget get _titleAvatarRow {
    return TitleAvatarRow(
        isDisabled: (widget.isEdit && widget.sesh.participantIds.length >= 2),
        isSesh: true,
        seshProgram: _sesh,
        onSeshProgramChange: (dynamic updatedSeshProgram) {
          setState(() => _onChangeSesh(updatedSeshProgram));
          updateLink(updatedSeshProgram, linkTextEditingController,
              _onChangeSesh, context);
        });
  }

  Widget get _intensitySexRow {
    return IntensitySexRow(
      isDisabled: (widget.isEdit && widget.sesh.participantIds.length >= 2),
      iconSize: _iconSize,
      sesh: _sesh,
      onChangedSesh: _onChangeSesh,
    );
  }

  Widget get _locationRow {
    return LocationRow(
      setOriginalLink: _setOriginalLink,
      originalLink: originalLink,
      autovalidateMode: autovalidateMode,
      formKey: _formKey,
      passwordController: passwordController,
      textEditingController: linkTextEditingController,
      sesh: _sesh,
      disableAutoValidation: _setAutoValidation,
      onChangedSesh: _onChangeSesh,
    );
  }

  Widget get _timeRow {
    return TimeRow(
        sesh: _sesh,
        onChangedSesh: _onChangeSesh,
        setStartDate: _setStartDate,
        setStartTime: _setStartTime,
        setEndTime: _setEndTime,
        startDateFontColor:
            startDate == null ? FontColor.white : FontColor.deepBlue,
        startTimeFontColor:
            startTime == null ? FontColor.white : FontColor.deepBlue,
        endTimeFontColor:
            endTime == null ? FontColor.white : FontColor.deepBlue);
  }

  Widget get _seshTypeRow {
    return SeshTypeRow(
      sesh: _sesh,
      onChangedSesh: _onChangeSesh,
    );
  }

  Widget get _regularSeshFields {
    return RegularSeshFields(
      isDisabled: (widget.isEdit && widget.sesh.participantIds.length >= 2),
      sesh: _sesh,
      onChangedSesh: _onChangeSesh,
      recurrenceWidget: _recurrenceWidget,
    );
  }

  Widget get _recurrenceWidget {
    return RecurrenceWidget(
      isDisabled: (widget.isEdit && widget.sesh.participantIds.length >= 2),
      sesh: _sesh,
      onSeshChanged: _onChangeSesh,
    );
  }

  Widget get _eventFields {
    return EventFields(
      sesh: _sesh,
      onChangedSesh: _onChangeSesh,
      welcomeMessageInput: _welcomeMessageInput,
    );
  }

  Widget get _fundraiserFields {
    return FundraiserFields(
        sesh: _sesh,
        onChangedSesh: _onChangeSesh,
        welcomeMessageInput: _welcomeMessageInput);
  }

  Widget get _welcomeMessageInput {
    return WelcomeMessageInput(
        sesh: _sesh,
        welcomeMessageOnChange: (String value) => _sesh.welcomeMessage = value);
  }

  _saveButtonOnTap() async {
    if (_sesh.isVirtual) {
      if (_formKey.currentState!.validate()) {
        validate();
      } else {
        setState(() {
          autovalidateMode = AutovalidateMode.always;
        });
      }
    } else {
      validate();
    }
  }

  void validate() {
    String? errorMessage = _validate;
    if (errorMessage != null) {
      AppMethods.showToast(context, message: errorMessage);
    } else {
      if (widget.onDone != null) widget.onDone!(_sesh);
    }
  }

  String? get _validate {
    return seshDialogValidate(
        sesh: _sesh,
        startDate: startDate,
        startTime: startTime,
        endTime: endTime,
        isEdit: widget.isEdit,
        setTimesCallback: _setTimes);
  }

  void _setAutoValidation() {
    setState(() {
      autovalidateMode = AutovalidateMode.disabled;
    });
  }

  void _setOriginalLink(String value) {
    originalLink = value;
  }

  void _setTimes() {
    _sesh.startTime = DateTime(_sesh.startTime!.year, _sesh.startTime!.month,
        _sesh.startTime!.day, startTime!.hour, startTime!.minute);
    _sesh.endTime = DateTime(_sesh.startTime!.year, _sesh.startTime!.month,
        _sesh.startTime!.day, endTime!.hour, endTime!.minute);
  }

  _onChangeSesh(dynamic updatedSesh) {
    setState(() => _sesh = updatedSesh);
    if (widget.saveTempData != null) widget.saveTempData!(_sesh);
  }

  _setStartDate(DateTime value) => setState(() => startDate = value);
  _setStartTime(TimeOfDay value) =>
      setState(() => startTime = TimeOfDay(hour: value.hour, minute: value.minute));
  _setEndTime(TimeOfDay value) =>
      setState(() => endTime = TimeOfDay(hour: value.hour, minute: value.minute));

  bool get _isRegular => _sesh.seshType == SeshType.regular.name;
  bool get _isEvent => _sesh.seshType == SeshType.event.name;
  bool get _isFundraiser => _sesh.seshType == SeshType.fundraiser.name;
}
