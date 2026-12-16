import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/controllers/navigation.dart';

void showHealthCard(context, {
  required String healthCardUserId,
  Program? program,
  Function(Participant newParticipant)? onSubmit,
  bool alreadyInProgram = false,
  bool isMatch = false,
  Map<String, dynamic>? programAuthorLocation,
  String buttonText = ''
}) {
  Navigation.goToFullScreenHealthCard(
    context,
    isUserInProgramLocation: isMatch,
    showConversionRateTerms: isMatch,
    programAuthorLocation: programAuthorLocation,
    healthCardUserId: healthCardUserId,
    program: program,
    onSubmit: onSubmit,
    alreadyInProgram: alreadyInProgram,
    priceText: buttonText
  );
}