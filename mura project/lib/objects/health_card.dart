import 'package:mura/miscellaneous/constants/app_constants.dart';

class HealthCard {
  HealthCard({
    this.weight,
    this.height,
    this.heartCondition = false,
    this.chestPainDuringActivity = false,
    this.chestPainAtRest = false,
    this.dizzyLossOfConscious = false,
    this.boneOrJoinProblem = false,
    this.drugsForBPOrHeartCondition = false,
    this.emergencyContact,
    this.deepHealthCards,
    this.basicsVisibleFields
  });

  double? weight;
  int? height;
  bool heartCondition;
  bool chestPainDuringActivity;
  bool chestPainAtRest;
  bool dizzyLossOfConscious;
  bool boneOrJoinProblem;
  bool drugsForBPOrHeartCondition;
  String? emergencyContact;
  List<dynamic>? deepHealthCards;
  List<dynamic>? basicsVisibleFields;

  factory HealthCard.fromMap(Map<String, dynamic> json) {
    return HealthCard(
      weight: json[AppConstants.weight],
      height: json[AppConstants.height],
      heartCondition: json[AppConstants.heartCondition],
      chestPainDuringActivity: json[AppConstants.chestPainDuringActivity],
      chestPainAtRest: json[AppConstants.chestPainAtRest],
      dizzyLossOfConscious: json[AppConstants.dizzyLossOfConscious],
      boneOrJoinProblem: json[AppConstants.boneOrJointProblem],
      drugsForBPOrHeartCondition: json[AppConstants.drugsForBPOrHeartCondition],
      emergencyContact: json[AppConstants.healthCardEmergencyContact],
      deepHealthCards: json[AppConstants.deepHealthCards],
      basicsVisibleFields: json[AppConstants.basicsVisibleFields],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.weight: weight,
      AppConstants.height: height,
      AppConstants.heartCondition: heartCondition,
      AppConstants.chestPainDuringActivity: chestPainDuringActivity,
      AppConstants.chestPainAtRest: chestPainAtRest,
      AppConstants.dizzyLossOfConscious: dizzyLossOfConscious,
      AppConstants.boneOrJointProblem: boneOrJoinProblem,
      AppConstants.drugsForBPOrHeartCondition: drugsForBPOrHeartCondition,
      AppConstants.healthCardEmergencyContact: emergencyContact,
      AppConstants.deepHealthCards: deepHealthCards,
      AppConstants.basicsVisibleFields: basicsVisibleFields
    };
  }

  HealthCard copyWith({
    double? weight,
    int? height,
    bool? heartCondition,
    bool? chestPainDuringActivity,
    bool? chestPainAtRest,
    bool? dizzyLossOfConscious,
    bool? boneOrJoinProblem,
    bool? drugsForBPOrHeartCondition,
    String? emergencyContact,
    List<dynamic>? deepHealthCards,
    List<dynamic>? basicsVisibleFields
  }) {
    return HealthCard(
      weight: weight ?? this.weight,
      height: height ?? this.height,
      heartCondition: heartCondition ?? this.heartCondition,
      chestPainDuringActivity: chestPainDuringActivity ?? this.chestPainDuringActivity,
      chestPainAtRest: chestPainAtRest ?? this.chestPainAtRest,
      dizzyLossOfConscious: dizzyLossOfConscious ?? this.dizzyLossOfConscious,
      boneOrJoinProblem: boneOrJoinProblem ?? this.boneOrJoinProblem,
      drugsForBPOrHeartCondition: drugsForBPOrHeartCondition ?? this.drugsForBPOrHeartCondition,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      deepHealthCards: deepHealthCards ?? this.deepHealthCards,
      basicsVisibleFields: basicsVisibleFields ?? this.basicsVisibleFields
    );
  }

  // Height is always broken into 2 parts, either Ft and in or m and cm
  // Height should always be stored as in or cm, and then the values can be calculated
  int? heightFirstPortion({required bool basedInUs}) =>
      _heightPortion(basedInUs: basedInUs, firstPortion: true);
  int? heightSecondPortion({required bool basedInUs}) =>
      _heightPortion(basedInUs: basedInUs, firstPortion: false);
  int? _heightPortion({required bool basedInUs, required bool firstPortion}) {
    if (height != null) {
      int unitDivisor = basedInUs ? 12 : 100;
      if (!firstPortion && !basedInUs) {
        return height!; // If not based in US, then height is stored in cm
      }
      return firstPortion ? height! ~/ unitDivisor : height! % unitDivisor;
    } else {
      return null;
    }
  }
}
