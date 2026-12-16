import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/cloud_messaging.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/firebase_options.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/location_model.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/screens/home/home.dart';
import 'package:mura/screens/sign_in/main_signin.dart';
import 'package:mura/utils/wrappers/offline_builder_model.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'controllers/app_preferences.dart';
import 'models/checklist_model.dart';
import 'models/signup_model.dart';
import 'models/user_model.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

final navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// Avoid Hybrid composition to use blur with maps
  final GoogleMapsFlutterPlatform mapsImplementation =
      GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is GoogleMapsFlutterAndroid) {
    // Force Hybrid Composition mode.
    mapsImplementation.useAndroidViewSurface = false;
  }

  final newInstall = await AppPreferences.isNewInstall();
  final userId = await AppPreferences.getUserId();
  final userPin = await AppPreferences.getPin() ?? "";
  await AppPreferences.setPinUnlockedState(false); //reset on app restart to trigger pin pu
  AppPreferences.noLongerNewInstall();
  final destination = userId.isNotBlank
      ? HomePage(isNotification: false, userId: userId, isSignUp: false, userPin: userPin,)
      : MainSignIn(
          isNewInstall: newInstall,
        );

  CloudMessaging cloudMessaging = CloudMessaging(navigatorKey, userId, userPin);
  await cloudMessaging.getIOSPermission();
  cloudMessaging
      .getFCMToken()
      .then((value) => AppPreferences.setFCMtoken(value ?? ""));
  cloudMessaging.initFcm();
  await cloudMessaging.initAwesomeNotification();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  if (defaultTargetPlatform == TargetPlatform.android) {
    int version = await DeviceInfoPlugin()
        .androidInfo
        .then((value) => value.version.sdkInt);
    debugPrint("Hi: $version");
    if (version >= 13) {
      // App permissions.
      final status = await [
        Permission.notification,
        Permission.videos,
        Permission.audio,
      ].request();

      for (PermissionStatus status in status.values) {
        if (!status.isGranted) {
          await SystemNavigator.pop();
          break;
        }
      }
    }
  }
  await FirebaseAppCheck.instance.activate(
    webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
  );

  runApp(MyApp(destination: destination));
}

class MyApp extends StatelessWidget {
  final Widget destination;
  const MyApp({Key? key, required this.destination}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScopedModel<OfflineBuilderModel>(
      model: OfflineBuilderModel(),
      child: ScopedModel<UserModel>(
        model: UserModel(),
        child: ScopedModel<SignupModel>(
          model: SignupModel(),
          child: ScopedModel<TrackModel>(
            model: TrackModel(),
            child: ScopedModel<ChecklistModel>(
              model: ChecklistModel(),
              child: ScopedModel<LocationModel>(
                  model: LocationModel(),
                  child: MaterialApp(
                      navigatorKey: navigatorKey,
                      navigatorObservers: const [],
                      debugShowCheckedModeBanner: false,
                      theme: ThemeData(
                        fontFamily: 'Nunito',
                        useMaterial3: true,
                        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.mainAccent),
                        floatingActionButtonTheme:
                                FloatingActionButtonThemeData(
                          backgroundColor: AppColors.mainAccent,
                        ),
                      ),
                      home: destination)),
            ),
          ),
        ),
      ),
    );
  }
}