import 'package:mura/extensions/date_time.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';

String? seshDialogValidate(
    {required Sesh sesh,
    required startDate,
    required startTime,
    required endTime,
    required isEdit,
    required Function setTimesCallback}) {
  if (sesh.title.trim().isEmpty) {
    return AppLanguage.titleError;
  }

  if (!sesh.lowIntensity && !sesh.midIntensity && !sesh.highIntensity) {
    return AppLanguage.noIntensityError;
  }
  if (!sesh.forMen && !sesh.forWomen) return AppLanguage.noSexError;
  if (sesh.location == null && !sesh.isVirtual) return AppLanguage.noLocationError;
  if (!sesh.isRecurring && startDate == null) return AppLanguage.noStartDateError;
  if (!sesh.isRecurring && startTime == null) return AppLanguage.noStartTimeError;
  if (!sesh.isRecurring && endTime == null) return AppLanguage.noEndTimeError;
  if (!sesh.isRecurring &&
      TimeStamp.fromDateAndTime(dateTime: startDate!, timeOfDay: startTime!).hasPassed &&
      !isEdit) {
    return AppLanguage.startHasPassedError;
  }
  if (!sesh.isRecurring &&
      TimeStamp.fromDateAndTime(dateTime: startDate!, timeOfDay: startTime!).hasPassed &&
      !isEdit) {
    return AppLanguage.startHasPassedError;
  }

  if (!sesh.isRecurring && startTime!.hour > endTime!.hour) {
    return AppLanguage.startTimeError;
  } else if (!sesh.isRecurring && startTime!.hour == endTime!.hour && startTime!.minute > endTime!.minute) {
    return AppLanguage.startTimeError;
  }
  if (sesh.seshType == SeshType.regular.name) {
    if (sesh.isRecurring) {
      if (sesh.recurrenceStartDate == null) return AppLanguage.noRecurrenceStartDateError;
      if (sesh.recurrenceEndDate == null) return AppLanguage.noRecurrenceEndDateError;
      if (sesh.occurrences!.isEmpty) return AppLanguage.noOccurrencesError;
    }
    if (sesh.focus == null || sesh.focus!.trim().isEmpty) return AppLanguage.focusError;
    if (sesh.isOpen == null ) return AppLanguage.accessError;
  }
  if (sesh.seshType == SeshType.event.name) {
    if (sesh.eventTicketPrice == null || sesh.eventTicketPrice!.isNegative) {
      return AppLanguage.ticketPriceError;
    }
  }
  if (sesh.seshType == SeshType.fundraiser.name) {
    if (sesh.fundGoalAmount == null || sesh.fundGoalAmount!.isNegative) {
      return AppLanguage.goalAmountError;
    }
  }
  if (sesh.seshType == SeshType.event.name || sesh.seshType == SeshType.fundraiser.name) {
    if (sesh.purpose == null || sesh.purpose!.trim().isEmpty) return AppLanguage.purposeError;
    if (sesh.welcomeMessage == null || sesh.welcomeMessage!.trim().isEmpty) {
      return AppLanguage.welcomeMessageError;
    }
  }

  return null;
}
