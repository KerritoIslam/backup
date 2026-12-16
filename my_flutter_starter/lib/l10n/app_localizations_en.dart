import 'app_localizations.dart';

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Flutter Starter';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get email => 'Email';

  @override
  String get signIn => 'Sign In';

  @override
  String get register => 'Register';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get welcomeBack => 'Welcome Back!';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get enterUsername => 'Enter your username';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get or => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithGithub => 'Continue with GitHub';

  @override
  String get continueWithFacebook => 'Continue with Facebook';

  @override
  String get completingOAuthSignIn => 'Completing OAuth sign in...';

  @override
  String oauthFailed(String error) {
    return 'OAuth failed: $error';
  }

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinUs => 'Join Us!';

  @override
  String get createYourAccount => 'Create your account to get started';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get reEnterPassword => 'Re-enter your password';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get accountCreatedSuccess => 'Account created successfully! Please login.';

  @override
  String get home => 'Home';

  @override
  String get welcome => 'Welcome';

  @override
  String welcomeUser(String username) {
    return 'Welcome, $username!';
  }

  @override
  String get exampleGraphQL => 'Example GraphQL';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get usernameRequired => 'Username is required';

  @override
  String get usernameTooShort => 'Username must be at least 3 characters';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Please enter a valid email';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get goHome => 'Go Home';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemMode => 'System';
}
