import 'app_localizations.dart';

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مشروع فلاتر';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get register => 'تسجيل';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get ok => 'موافق';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجح';

  @override
  String get welcomeBack => 'مرحباً بعودتك!';

  @override
  String get signInToContinue => 'قم بتسجيل الدخول للمتابعة';

  @override
  String get enterUsername => 'أدخل اسم المستخدم';

  @override
  String get enterPassword => 'أدخل كلمة المرور';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ ';

  @override
  String get or => 'أو';

  @override
  String get continueWithGoogle => 'المتابعة مع جوجل';

  @override
  String get continueWithGithub => 'المتابعة مع GitHub';

  @override
  String get continueWithFacebook => 'المتابعة مع فيسبوك';

  @override
  String get completingOAuthSignIn => 'جاري إكمال تسجيل الدخول...';

  @override
  String oauthFailed(String error) {
    return 'فشل تسجيل الدخول: $error';
  }

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get joinUs => 'انضم إلينا!';

  @override
  String get createYourAccount => 'أنشئ حسابك للبدء';

  @override
  String get enterEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get reEnterPassword => 'أعد إدخال كلمة المرور';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get accountCreatedSuccess => 'تم إنشاء الحساب بنجاح! يرجى تسجيل الدخول.';

  @override
  String get home => 'الرئيسية';

  @override
  String get welcome => 'مرحباً';

  @override
  String welcomeUser(String username) {
    return 'مرحباً، $username!';
  }

  @override
  String get exampleGraphQL => 'مثال GraphQL';

  @override
  String get invalidCredentials => 'بيانات الاعتماد غير صحيحة';

  @override
  String get usernameRequired => 'اسم المستخدم مطلوب';

  @override
  String get usernameTooShort => 'يجب أن يكون اسم المستخدم 3 أحرف على الأقل';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get passwordTooShort => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get unknownError => 'خطأ غير معروف';

  @override
  String get goHome => 'العودة للرئيسية';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get systemMode => 'النظام';
}
