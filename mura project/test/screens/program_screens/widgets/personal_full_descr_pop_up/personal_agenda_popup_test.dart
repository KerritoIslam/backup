import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/program_screens/widgets/personal_plan_pop_up/personal_plan_popup.dart';
import '../../../../test_helper_widgets/dialog_wrapper.dart';

void main() {
  late Program program;

  setUp(() {
    UserModel userModel = UserModel();
    userModel.userId = "TEST";
    program = Program.InitializeDraft(userModel);
    program.isGroup = false;
  });
  testWidgets('Personal Agenda Popup Render Test', (tester) async {
    Widget agenda = PersonalProgramNewClientPlanPopUp(
      program: program
    );
    
    String buttonText = "TEST";
    final widget = TestDialogWrapper(dialog: agenda, buttonText: buttonText,);

    await tester.pumpWidget(widget);

    await tester.tap(find.text(buttonText));
    await tester.pumpAndSettle();
    final textFinder = find.text('Days:');
    expect(textFinder, findsOneWidget);
  });
}