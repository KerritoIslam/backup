import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

class ProgramPoll {
  ProgramPoll({
    this.startTime,
    this.runTime,
    this.questions,
    this.id,
  }) {
    questions = questions ?? [ProgramPollQuestion(index: 0)];
  }

  DateTime? startTime;
  Duration? runTime;
  List<ProgramPollQuestion>? questions;
  String? id;

  factory ProgramPoll.fromMap(Map<String, dynamic> json) {
    final startTimeJson = json[AppConstants.startTime];
    final runTimeJson = json[AppConstants.runTime];
    final List questionsJson = json[AppConstants.questions] ?? [];
    return ProgramPoll(
        startTime: (startTimeJson as Timestamp?)?.toDate(),
        runTime: runTimeJson != null ? Duration(minutes: runTimeJson) : null,
        questions: questionsJson.map((e) => ProgramPollQuestion.fromMap(e)).toList(),
        id: json[AppConstants.id]);
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.startTime: startTime,
      AppConstants.runTime: runTime?.inMinutes,
      AppConstants.questions: questions?.map((e) => e.toMap()).toList(),
      AppConstants.id: id
    };
  }

  void updateQuestionListOnChange() {
    // Add blank question to end once user types into current last question
    int currLength = questions!.length;
    if (questions![currLength - 1].questionContent.isNotEmpty &&
        currLength < AppConstants.maxProgramPollQuestions) {
      questions!.add(ProgramPollQuestion(index: currLength));
    }
    // Remove last question if last 2 questions are blank
    if (questions![currLength - 2].questionContent.isEmpty &&
        questions![currLength - 1].questionContent.isEmpty) {
      questions!.removeAt(currLength - 1);
    }
  }

  DateTime? get endTime {
    if (runTime != null && startTime != null) {
      return startTime!.add(runTime!);
    }
    return null;
  }

  bool get isBcasted => startTime != null;

  bool get pollHasEnded {
    if (startTime != null && endTime!.isBefore(DateTime.now())) {
      return true;
    } else {
      return false;
    }
  }

  String? timeRemainingString({Duration? duration}) => _timeAgoLeftString(custDuration: duration);

  Duration get timeRemainingDuration => endTime!.difference(DateTime.now());

  String? get postedAgoString => _timeAgoLeftString(postedAgo: true);

  String? _timeAgoLeftString({bool postedAgo = false, Duration? custDuration}) {
    late Duration duration;
    String suffix = postedAgo ? AppLanguage.agoTimeDifferential : AppLanguage.leftTimeDifferential;
    if (custDuration != null) {
      duration = custDuration;
    } else if (postedAgo && startTime != null) {
      duration = DateTime.now().difference(startTime!);
    } else if (!postedAgo && endTime != null) {
      duration = endTime!.difference(DateTime.now());
    }
    if (duration.inDays > 0) {
      return "${duration.inDays} ${duration.inDays == 1 ? AppLanguage.dayTimeUnit : AppLanguage.daysTimeUnit} $suffix";
    } else if (duration.inHours > 0) {
      return "${duration.inHours} ${duration.inHours == 1 ? AppLanguage.hrTimeUnit : AppLanguage.hrsTimeUnit} $suffix";
    } else if (duration.inMinutes > 0) {
      return "${duration.inMinutes} ${duration.inMinutes == 1 ? AppLanguage.minTimeUnit : AppLanguage.minsTimeUnit} $suffix";
    } else if (duration.inSeconds > 0) {
      return "${duration.inSeconds} ${duration.inSeconds == 1 ? AppLanguage.secTimeUnit : AppLanguage.secsTimeUnit} $suffix";
    } else {
      return null;
    }
  }

  RunTimeUnit get runTimeUnit {
    if (runTime != null) {
      if (runTime!.inMinutes == 0) {
        return RunTimeUnit.min;
      } else if (runTime!.inMinutes % AppConstants.minInADay == 0) {
        return RunTimeUnit.day;
      } else if (runTime!.inMinutes % 60 == 0) {
        return RunTimeUnit.hr;
      } else {
        return RunTimeUnit.min;
      }
    }
    return RunTimeUnit.min;
  }

  String runTimeUnitDisplayString(RunTimeUnit? rtu) {
    switch (rtu) {
      case RunTimeUnit.min:
        return AppLanguage.minsTimeUnit;
      case RunTimeUnit.hr:
        return AppLanguage.hrsTimeUnit;
      case RunTimeUnit.day:
        return AppLanguage.daysTimeUnit;
      default:
        return "";
    }
  }

  int? get runTimeConvertedValue {
    switch (runTimeUnit) {
      case RunTimeUnit.min:
        return runTime?.inMinutes;
      case RunTimeUnit.hr:
        return runTime?.inHours;
      case RunTimeUnit.day:
        return runTime?.inDays;
      default:
        return null;
    }
  }

  static Duration? runTimeStringToDuration(String value, RunTimeUnit runTimeUnit) {
    int? valueAsInt = int.tryParse(value);
    if (valueAsInt != null) {
      switch (runTimeUnit) {
        case RunTimeUnit.min:
          return Duration(minutes: valueAsInt);
        case RunTimeUnit.hr:
          return Duration(hours: valueAsInt);
        case RunTimeUnit.day:
          return Duration(days: valueAsInt);
        default:
          return null;
      }
    } else {
      return null;
    }
  }

  int get totalUniqueVotes {
    return questions
            ?.expand((quest) => quest.choicesOptions ?? [])
            .expand((cos) => (cos as ProgramPollChoicesOption).votes ?? [])
            .toList()
            .toSet()
            .length ??
        0;
  }

  bool memberHasVoted(String userId) {
    return questions!.any((q) => q.choicesOptions!.any((co) => co.votes!.contains(userId)));
  }
}

enum RunTimeUnit { min, hr, day }

class ProgramPollQuestion {
  ProgramPollQuestion(
      {this.questionContent = "",
      this.choicesOptions,
      this.multiSelect = false,
      required this.index,
      this.votes}) {
    choicesOptions = choicesOptions ?? [ProgramPollChoicesOption(index: 0)];
    votes = votes ?? [];
  }

  String questionContent;
  List<ProgramPollChoicesOption>? choicesOptions;
  bool multiSelect;
  int index;
  List<String>? votes;

  factory ProgramPollQuestion.fromMap(Map<String, dynamic> json) {
    final List choicesOptionsList =
        json[AppConstants.choicesOptions] ?? [ProgramPollChoicesOption(index: 0)];
    final List votesList = json[AppConstants.votes] ?? [];
    return ProgramPollQuestion(
        questionContent: json[AppConstants.questionContent] ?? "",
        choicesOptions: choicesOptionsList.map((e) => ProgramPollChoicesOption.fromMap(e)).toList(),
        multiSelect: json[AppConstants.multiSelect] ?? false,
        index: json[AppConstants.index],
        votes: votesList.map((e) => e.toString()).toList());
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.questionContent: questionContent,
      AppConstants.choicesOptions: choicesOptions?.map((e) => e.toMap()).toList(),
      AppConstants.multiSelect: multiSelect,
      AppConstants.index: index,
      AppConstants.votes: votes
    };
  }

  void updateChoicesOptionsListOnChange() {
    // Add blank choiceOption to end once user types into current last choiceOption
    int currLength = choicesOptions!.length;
    if (choicesOptions![currLength - 1].choiceOptionContent.isNotEmpty &&
        currLength < AppConstants.maxProgramPollQuestionOptionsChoices) {
      choicesOptions!.add(ProgramPollChoicesOption(index: currLength));
    }
    // Remove last choiceOption if last 2 choiceOptions are blank
    if (choicesOptions![currLength - 2].choiceOptionContent.isEmpty &&
        choicesOptions![currLength - 1].choiceOptionContent.isEmpty) {
      choicesOptions!.removeAt(currLength - 1);
    }
  }
}

class ProgramPollChoicesOption {
  ProgramPollChoicesOption({this.choiceOptionContent = "", this.votes, required this.index}) {
    votes = votes ?? [];
  }

  String choiceOptionContent;
  List<String>? votes;
  int index;

  factory ProgramPollChoicesOption.fromMap(Map<String, dynamic> json) {
    final List votesList = json[AppConstants.votes] ?? [];
    return ProgramPollChoicesOption(
        choiceOptionContent: json[AppConstants.choiceOptionContent] ?? "",
        votes: votesList.map((e) => e.toString()).toList(),
        index: json[AppConstants.index]);
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.choiceOptionContent: choiceOptionContent,
      AppConstants.votes: votes,
      AppConstants.index: index,
    };
  }
}
