import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/goal.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/program_screens/widgets/personal_plan_pop_up/widgets/hrs_per_day.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/occurrence_scheduler.dart';
import 'package:mura/widgets/program_dialog_content/functions/program_dialog_validate.dart';
import 'package:mura/widgets/program_dialog_content/functions/rate_validate.dart';
import 'package:mura/widgets/program_dialog_content/widgets/frequency_fields/widgets/frequency_dropdown.dart';
import 'package:mura/widgets/program_dialog_content/widgets/frequency_fields/widgets/start_date.dart';
import 'package:mura/widgets/program_dialog_content/widgets/goals_panel.dart';
import 'package:mura/widgets/program_dialog_content/widgets/rate_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class PersonalProgramNewClientPlanPopUp extends StatefulWidget {
  const PersonalProgramNewClientPlanPopUp({super.key, required this.program});

  final Program program;

  @override
  State<PersonalProgramNewClientPlanPopUp> createState() =>
      _PersonalProgramNewClientPlanPopUpState();
}

class _PersonalProgramNewClientPlanPopUpState extends State<PersonalProgramNewClientPlanPopUp> {
  final GlobalKey<ProgramHrsPerDayFieldState> _hrsPerDayKey =
      GlobalKey<ProgramHrsPerDayFieldState>();
  late Program _program;

  @override
  void initState() {
    _program = widget.program;
    _program.finalRate = _program.originalRate;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
        child: Column(children: [
          Expanded(
              child: SingleChildScrollView(
                  child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _topRow,
              Space(),
              _secondRow,
              Space(),
              _occurrenceSection,
              Space(spacing: Spacing.large),
              _goalSection,
              Space(),
            ],
          ))),
          Space(spacing: Spacing.small),
          _buttonsRow
        ]));
  }

  Widget get _topRow => 
    SizedBox(
      height: MediaQuery.of(context).size.height*0.05,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ProgramRateField(
              program: _program,
              onProgramChange: _onProgramChange,
              isProgramCreate: false,
            )
          ),
          Space(),
          Expanded(
            child: ProgramHrsPerDayField(
              key: _hrsPerDayKey,
              program: _program,
              isAgenda: true
            )
          ),
        ]
      ),
    );

  Widget get _secondRow => Row(children: [
        Expanded(
            flex: 4,
            child: ProgramFrequencyDropdown(
              program: _program,
              onProgramChange: _onProgramChange,
            )),
        Space(),
        Expanded(
          flex: 3,
          child: ProgramStartDateField(
            program: _program,
            onProgramChange: _onProgramChange,
          ),
        )
      ]);

  Widget get _occurrenceSection => Row(children: [
        Expanded(
            child: OccurrenceScheduler(
          seshProgram: _program,
          onSeshProgramChange: (dynamic program) {
            _onProgramChange(program);
            _recalculateHrsPerDay();
          },
        )),
      ]);

  Widget get _goalSection => Visibility(
        visible: _goalVisible,
        replacement: SizedBox(
          height: MediaQuery.of(context).size.height * .1,
          child: TextDisplay(
            text: AppLanguage.agendaGoalNotReadyMessage,
            textAlign: TextAlign.center,
          ),
        ),
        child: Row(children: [
          Expanded(
              child: GoalsPanel(
                  program: _program,
                  onGoalUpsert: (Goal? goal) =>
                      goal != null ? setState(() => _program.goal = goal) : null,
                  onGoalTitleChange: (String value) => setState(() => _program.goal!.title = value),
                  selectableDays: _program.occurrences!.bothTimesSetDaysList)),
        ]),
      );

  Widget get _buttonsRow => Row(children: [
        Expanded(
          flex: 2,
          child: BaseButton(
            color: _validateForm() == null ? AppColors.mainAccent : AppColors.disabledButton,
            text: AppLanguage.sendToClient,
            onTap: () => _onTapUpdateSend(),
          )
        ),
        Space(),
        Expanded(
          child: BaseButton(
              color: AppColors.stopAccent,
              text: AppLanguage.dismiss,
              onTap: () => Navigator.pop(context)),
        )
      ]);

  void _onProgramChange(Program updatedProgram) => setState(() {
    _program = updatedProgram;
    final error = _validateForm();
    if(error != null){
      final database = Database();
      database.updateProgram(_program.id!, _program.toMap()).then((value) => debugPrint('autosaved P'));
    } else {
      debugPrint('Cant autosave: $error');
    }
  });

  bool get _goalVisible =>
      _program.frequency != null && _program.startDate != null && _program.occurrences!.isNotEmpty;

  void _recalculateHrsPerDay() =>
      _hrsPerDayKey.currentState?.resetControllerText(_program.occurrences!.getHrsPerDay);

  void _onTapUpdateSend() async {
    String? error = _validateForm();
    if (error != null) {
      AppDialog.messageDialog(context, message: error);
    } else {
      Database database = Database();
      setState(() => _program.personalProgramStage = PersonalProgramStage.planSentToClient);
      // Ensure the program is sent
      database.updateProgram(_program.id!, _program.toMap()).then((bool successfullySent) async {
        if (successfullySent) {
          await _checkForRateChange(database);
          await _writeChatInformationMessage(database, AppLanguage.pendingClientApproval);
          Navigator.pop(context);
          AppMethods.showToast(context, message: AppLanguage.planSentToClient);
        } else {
          AppDialog.messageDialog(context, message: AppLanguage.unableToSendPlan);
        }
      });
    }
  }

  // All fields must be filled out in order to submit the form
  String? _validateForm() {
    String? rateResult = rateValidate(_program.finalRate, isGroup: false) ??
        (_program.finalRate == null ? AppLanguage.rateError : null);
    if (rateResult != null) return rateResult;
    if (_program.hrsPerDay == null || _program.hrsPerDay! <= 0) {
      return AppLanguage.programHrsPerDayEmpty;
    }
    if (_program.frequency == null) return AppLanguage.programFrequencyEmpty;
    if (_program.startDate == null) return AppLanguage.noStartDateError;
    if (_program.occurrences!.isEmpty) return AppLanguage.noOccurrencesError;
    String? goalResult = goalValidate(_program, isAgenda: true);
    if (goalResult != null) return goalResult;
    return null;
  }

  Future _checkForRateChange(Database database) async {
    if (_program.originalRate != _program.finalRate) {
      return _writeChatInformationMessage(
          database,
          AppLanguage.hourlyRateChange(
              _program.originalRate, _program.finalRate, AppLanguage.dollarSign));
    }
  }

  Future _writeChatInformationMessage(Database database, String message) async =>
      await database.uploadSeshProgramChatMessage(
          chatId: _program.chatId!,
          onDone: (docId) {},
          message: ChatMessage(
                   author: _program.author,
                  content: message,
                  datetime: TimeStamp.now(),
                  isInformationLine: true)
              .toMap());
}
