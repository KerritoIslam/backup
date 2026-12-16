import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/objects/frequency.dart';
import 'package:mura/objects/occurrence.dart';
import 'package:mura/objects/sesh_program.dart';

String getPeriods(Program program) {
  if ((program.isGroup != null && program.isGroup!) || program.planHasBeenSet) {
    return program.occurrences!.programViewTimeString;
  } else {
    Map<String, bool> periods = program.availablePeriods;
    List<String> periodStrings = [];
    if (periods[AppConstants.availableMornings] ?? false) periodStrings.add(AppLanguage.mornings);
    if (periods[AppConstants.availableAfternoons] ?? false) periodStrings.add(AppLanguage.afternoons);
    if (periods[AppConstants.availableEvenings] ?? false) periodStrings.add(AppLanguage.evenings);
    return periodStrings.join(" ");
  }
}

String getDaysString(Program program)
{
  List<int> days = program.isGroup != null && program.isGroup! || program.planHasBeenSet
    ? program.occurrences!.bothTimesSetDaysList : program.availableDays;
  days.sort();
  List<String> daysStrings = [];
  for (int dayIndex in days){
    daysStrings.add(AppLanguage.daysOfTheWeekLetter[dayIndex]);
  }
  return daysStrings.join(" ");
}

String getFrequencyString(Program program)
{
  if (program.isGroup! || program.planHasBeenSet) {
    return Frequency.allFrequencies.firstWhere((freq) => 
      (program.frequency ?? Frequency(frequencyType: FrequencyType.weekly)) == freq).displayName;
  } else {
    List<Frequency> availFreq = program.availableFrequencies ?? [];
    List<String> freqStrings = availFreq.map((freq) => freq.displayName).toList();
    return freqStrings.join(', ');
  }
}

String? getMonthlyOccurenceString(Program program)
{
  if ((program.isGroup! || program.planHasBeenSet) && program.frequency != null && program.frequency!.isMonthlyOrMore && program.occurrences!.monthlyOccurrenceType != null) {
    return " (${program.occurrences!.monthlyOccurrenceType!.tostring()})";
  }
  return "";
}