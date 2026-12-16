import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/program_dialog_content/functions/comma_delimited_validate.dart';
import 'package:mura/widgets/program_dialog_content/functions/rate_validate.dart';

String? programDialogValidate({required Program program}) {
  if (_stringFieldValidate(program.title)) {
    return AppLanguage.titleError;
  }
  if (_stringFieldValidate(program.avatar)) {
    return AppLanguage.programCreateNoPhoto;
  }
  String? deetsResult = deetsValidate(program);
  if (deetsResult != null) return deetsResult;
  String? availFreqResult = availFreqValidate(program);
  if (availFreqResult != null) return availFreqResult;
  if (program.isGroup != null && !program.isGroup!) {
    String? goalResult = goalValidate(program);
    if (goalResult != null) return goalResult;
  }
  String? plusesValidate = commaDelimitedValidate(program.pluses.join(","), AppLanguage.pluses);
  if (plusesValidate != null) {
    return plusesValidate;
  }
  if (program.isGroup != null) {
    double? rate = program.isGroup! ? program.finalRate : program.originalRate;
    String? rateResult = rateValidate(rate, isGroup: program.isGroup!) 
      ?? (rate == null ? AppLanguage.rateError : null);
    if (rateResult != null) return rateResult;   
  }
  if (program.isOpen == null) return AppLanguage.accessError;
  if (program.linkedStudys.isEmpty && program.linkedVideos.isEmpty) return AppLanguage.dontForgetStudyVideo; 
  return null;
}

String? deetsValidate(Program program) {
  if (!program.lowIntensity && !program.midIntensity && !program.highIntensity) {
    return AppLanguage.noIntensityError;
  }
  if (program.capacity == null) {
    return AppLanguage.programCreateNoCapacityError;
  }
  if (program.isGroup != null && program.isGroup! && program.capacity! < 2) {
    return AppLanguage.programCreateCapacityLessThanTwoError;
  }
  if (!program.forMen && !program.forWomen) {
    return AppLanguage.noSexError;
  }
  if(program.location == null && !program.isVirtual) {
    return AppLanguage.noLocationError;
  }
  if (program.isGroup == null) {
    return AppLanguage.programCreateNoIsGroupSelectedError;
  }
  if (_stringFieldValidate(program.description)) {
    return AppLanguage.programCreateNoDescriptionError;
  }
  if (program.focus.isEmpty) {
    return AppLanguage.programCreateNoFocusError;
  }
  String? focusValidate = commaDelimitedValidate(program.focus.join(","), AppLanguage.focus);
  if (focusValidate != null) {
    return focusValidate;
  }
  return null;
}

String? availFreqValidate(Program program) {
  if (program.isGroup != null && !program.isGroup!) {
    if(program.availableFrequencies == null || program.availableFrequencies!.isEmpty) {
      return AppLanguage.availableFrequenciesError;
    }
    if(program.availableDays.isEmpty) {
      return AppLanguage.availableDaysError;
    }
    if(!program.availablePeriods.containsValue(true)) {
      return AppLanguage.availablePeriodsError;
    }
  }
  if (program.isGroup != null && program.isGroup!) {
    if(program.frequency == null) return AppLanguage.noFrequencyError;
    if(program.startDate == null) return AppLanguage.noStartDateError;
    if(program.occurrences!.isEmpty) return AppLanguage.noOccurrencesError;
  }
  return null;
}

String? goalValidate(Program program, {bool isAgenda = false}) {
  if (program.goal != null) {
    bool showGoal = _showGoal(program, isAgenda);
    if (_goalDoesNotHaveTitleAndStep(showGoal, program)) {
      return AppLanguage.programGoalError;
    }
    if (_anyStepHasNullStartDate(program)) {
      return AppLanguage.actionStepNullStartDateError;
    }
  }
  return null;
}

bool _showGoal(Program program, bool isAgenda) => 
  (((program.isGroup ?? true) || program.isPlanAccepted) && program.goal != null) || isAgenda;

bool _goalDoesNotHaveTitleAndStep(bool showGoal, Program program) => 
  showGoal && (program.goal!.title == AppLanguage.draftGoalTitle || 
    program.goal!.steps == null || program.goal!.steps!.isEmpty);

bool _anyStepHasNullStartDate(Program program) =>
  program.goal!.steps != null && program.goal!.steps!.where((e) => e.startDate == null).isNotEmpty;

bool _stringFieldValidate(String? value) => value == null || value.trim().isEmpty;