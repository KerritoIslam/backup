import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/app_preferences.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserType { business, expert, family, individual, trainer, mura }
final _usersCollection = "users";

UserType? userTypeFromString(String? value) {
  switch (value) {
    case AppConstants.business:
      return UserType.business;
    case AppConstants.expert:
      return UserType.expert;
    case AppConstants.family:
      return UserType.family;
    case AppConstants.individual:
      return UserType.individual;
    case AppConstants.trainer:
      return UserType.trainer;
    case AppConstants.mura:
      return UserType.mura;
    default:
      return null;
  }
}

UserType? familyTypeFromString(String? value) {
  switch (value) {
    case AppConstants.expert:
      return UserType.expert;
    case AppConstants.individual:
      return UserType.individual;
    case AppConstants.trainer:
      return UserType.trainer;
    default:
      return null;
  }
}


extension UserTypeExtension on UserType {
  String get title {
    switch (this) {
      case UserType.business:
        return AppConstants.business;
      case UserType.expert:
        return AppConstants.expert;
      case UserType.family:
        return AppConstants.family;
      case UserType.individual:
        return AppConstants.individual;
      case UserType.trainer:
        return AppConstants.trainer;
      case UserType.mura:
        return AppConstants.expert;
    }
  }

  bool? get isConsumer {
    switch (this) {
      case UserType.business:
      case UserType.expert:
      case UserType.trainer:
        return false;
      case UserType.family:
      case UserType.individual:
        return true;
      default:
        return null;
    }
  }

  bool? get isProvider {
    switch (this) {
      case UserType.business:
      case UserType.expert:
      case UserType.trainer:
      case UserType.mura:
      case UserType.family:
        return true;
      case UserType.individual:
        return false;
      default:
        return null;
    }
  }
}

class UserAuthentication {
  static Future<int?> nSignInMethods(String email) async {
    try {
      final signInMethods =
      await FirebaseAuth.instance.fetchSignInMethodsForEmail(email);
      return signInMethods.length;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> checkEmailExist(String enteredEmail) async {
    final querySnapshot = await FirebaseFirestore.instance
      .collection(_usersCollection)
      .where('email', isEqualTo: enteredEmail)
      .limit(1)
      .get();

    final emailExists = querySnapshot.docs.isNotEmpty;
    return emailExists;
  }

  static Future<String?> passwordReset(String email) async {
    try {
      final isEmailExist = await checkEmailExist(email);

      if (!isEmailExist) {
        return AppLanguage.emailDoesNotExist;
      }

      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return AppLanguage.invalidEmailError;
        case 'user-not-found':
          return AppLanguage.noUserFound;
        default:
          return e.message;
      }
    } catch (e) {
      return AppLanguage.unableToReset;
    }
  }

  static Future<Object?> attemptLogin(
      String email, String phone, bool isPhoneAccess, String password) async {
    if(!isPhoneAccess){
      return attemptLoginWithEmail(email,password);
    }else{
      return attemptLoginWithPhone(phone, password);
    }
  }

  static Future<Object?> attemptLoginWithEmail(
      String email, String password) async {
    try {
      final user = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      return user;
    } on FirebaseAuthException {
      return AppLanguage.tryAgain;
    } catch (e) {
      return AppLanguage.tryAgain;
    }
  }

  static Future<Object?> attemptLoginWithPhone(
      String phone, String password) async {
    try {
      // Check if the phone number exists in the database
      final userRecord = await FirebaseFirestore.instance
          .collection(AppConstants.users)
          .where(AppConstants.phoneNumber, isEqualTo: phone.trim())
          .limit(1)
          .get();
      if (userRecord.docs.isEmpty) {
        return AppLanguage.tryAgain;
      }
      // Retrieve the associated email
      final email = userRecord.docs.first.data()[AppConstants.email];
      // Sign in using the retrieved email and provided password
      final user = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      return user;
    } on FirebaseAuthException {
      return AppLanguage.tryAgain;
    } catch (e) {
      return AppLanguage.tryAgain;
    }
  }

  static signOut() {
    try {
      FirebaseAuth.instance.signOut();
      AppPreferences.signOut();
    } catch (e) {
      debugPrint('$e');
    }
  }

  static Future<String?> updateUserPassword(String newPassword) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        return AppLanguage.noUserFound;
      }

      await user.updatePassword(newPassword);
      return AppLanguage.passUpdateSucess;
    } on FirebaseAuthException catch(e) {
      switch(e.code) {
        case'requires-recent-login':
          return AppLanguage.relogin;
        case 'network-request-failed':
          return AppLanguage.tryAgain;
        default:
          return e.message;
      }
    } catch (error) {
      return AppLanguage.unableToReset;
    }
  }
}
