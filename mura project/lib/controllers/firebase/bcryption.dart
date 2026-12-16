import 'package:bcrypt/bcrypt.dart';

class Bcryption{
  static String encrypt(String value) => BCrypt.hashpw(value, BCrypt.gensalt());
  
  static bool match({required String value, required String encrypted}) {
    try {
      return BCrypt.checkpw(value, encrypted);
    } catch (e) {
      return false;
    }
  }
}