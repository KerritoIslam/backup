import 'package:flutter/material.dart';
import 'package:mura/objects/health_card.dart';
import 'package:mura/objects/participant.dart';

class BasicsData {
  BasicsData({
    required this.dateOfBirth,
    required this.age,
    required this.basedInUs,
    required this.weightController,
    required this.heightFirstController,
    required this.heightSecondController,
    required this.validateSecondHeight,
  });

  final DateTime dateOfBirth;
  final int age;
  final bool basedInUs;
  final TextEditingController weightController;
  final TextEditingController heightFirstController;
  final TextEditingController heightSecondController;
  final Function(TextEditingController, bool) validateSecondHeight;
}

class ParQData{
  ParQData({
    required this.addCommentsController,
  });
  final TextEditingController addCommentsController;
}

class HealthData {
  HealthData({
    required this.basicsData,
    required this.parqData,
    required this.currentUserIsHealthCardOwner,
    required this.saveUserHealthCard,
    required this.saveParticipantInfo,
    required this.healthCard,
    required this.participant,
  });

  final BasicsData basicsData;
  final ParQData parqData;
  final bool currentUserIsHealthCardOwner;
  final Function(HealthCard value) saveUserHealthCard;
  final Function(List<dynamic> value) saveParticipantInfo;
  final HealthCard healthCard;
  final Participant participant;
}