import 'package:flutter_test/flutter_test.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/participant.dart';
import 'package:mura/objects/sesh_program.dart';

void main() {
  late Program program;

  group('capacityRemainingString, group program, ladies and fellas', () {
    setUp(() {
      UserModel userModel = UserModel();
      userModel.userId = "1234";
      program = Program.InitializeDraft(userModel);
      program.isGroup = true;
      program.capacity = 3;
      program.forMen = true;
      program.forWomen = true;
    });

    test('started, close when begins, capacity full', () {
      program.closeWhenBegins = true;
      program.startDate = DateTime.now().subtract(Duration(days: 5));
      Participant part = Participant(userId: "test");
      for (int i = 0; i < 3; i++) {
        program.participants.add(part);
      }
      expect(program.capacityRemainingString, AppLanguage.programAlreadyStarted);
    });

    test('started, close when begins, capacity not full', () {
      program.closeWhenBegins = true;
      program.startDate = DateTime.now().subtract(Duration(days: 5));
      expect(program.capacityRemainingString, AppLanguage.programAlreadyStarted);
    });

    test('started, not close when begins, capacity not full, no participants', () {
      program.closeWhenBegins = false;
      program.startDate = DateTime.now().subtract(Duration(days: 5));
      expect(program.capacityRemainingString, AppLanguage.spotsLeft(3));
    });

    test('started, not close when begins, capacity not full, 2/3 participants', () {
      program.closeWhenBegins = false;
      program.startDate = DateTime.now().subtract(Duration(days: 5));
      Participant part = Participant(userId: "test");
      for (int i = 0; i < 2; i++) {
        program.participants.add(part);
      }
      expect(program.capacityRemainingString, AppLanguage.spotsLeft(1));
    });

    test('not started, close when begins, capacity not full, 2/3 participants', () {
      program.closeWhenBegins = true;
      program.startDate = DateTime.now().add(Duration(days: 5));
      Participant part = Participant(userId: "test");
      for (int i = 0; i < 2; i++) {
        program.participants.add(part);
      }
      expect(program.capacityRemainingString, AppLanguage.spotsLeft(1));
    });

    test('not started, close when begins, capacity full', () {
      program.closeWhenBegins = true;
      program.startDate = DateTime.now().add(Duration(days: 5));
      Participant part = Participant(userId: "test");
      for (int i = 0; i < 3; i++) {
        program.participants.add(part);
      }
      expect(program.capacityRemainingString, AppLanguage.programFull);
    });
  });

  group('capacityRemainingString, personal program', () {
    setUp(() {
      UserModel userModel = UserModel();
      userModel.userId = "1234";
      program = Program.InitializeDraft(userModel);
      program.isGroup = false;
      program.capacity = 1;
    });

    test('capacity full, both men and women', () {
      program.forMen = true;
      program.forWomen = true;
      Participant part = Participant(userId: "test");
      program.participants.add(part);
      expect(program.capacityRemainingString, AppLanguage.programFull);
    });

    test('capacity full, men only', () {
      program.forMen = true;
      program.forWomen = false;
      Participant part = Participant(userId: "test");
      program.participants.add(part);
      expect(program.capacityRemainingString, AppLanguage.programFull);
    });

    test('capacity not full, both men and women', () {
      program.forMen = true;
      program.forWomen = true;
      expect(program.capacityRemainingString, AppLanguage.spotsLeft(1));
    });

    test('capacity not full, men only', () {
      program.forMen = true;
      program.forWomen = false;
      expect(program.capacityRemainingString,
          "${AppLanguage.spotsLeft(1)} (${AppLanguage.fellasOnly.toLowerCase()})");
    });

    test('capacity not full, ladies only', () {
      program.forMen = false;
      program.forWomen = true;
      expect(program.capacityRemainingString,
          "${AppLanguage.spotsLeft(1)} (${AppLanguage.ladiesOnly.toLowerCase()})");
    });
  });
}
