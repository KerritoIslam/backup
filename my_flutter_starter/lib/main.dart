import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'core/env.dart';
import 'core/theme.dart';
import 'services/auth/auth_service.dart';
import 'services/auth/rest_auth_service.dart';
import 'services/api/api_service.dart';
import 'blocs/auth/auth_cubit.dart';
import 'blocs/theme/theme_cubit.dart';
import 'blocs/locale/locale_cubit.dart';
import 'blocs/connectivity/connectivity_cubit.dart';
import 'blocs/loading/loading_cubit.dart';
import 'blocs/registration/registration_cubit.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await Env.init();

  // Initialize REST API service (singleton - accessed through ApiService.instance)
  ApiService.instance;

  // Create auth service (REST API-based)
  final RestAuthService authService = RestAuthService();

  runApp(MyApp(
    authService: authService,
  ));
}

class MyApp extends StatelessWidget {
  final AuthService authService;

  const MyApp({
    super.key,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(authService)),
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => ConnectivityCubit()),
        BlocProvider(create: (_) => LoadingCubit()),
        BlocProvider(create: (_) => RegistrationCubit(authService)),
      ],
      child: Builder(
        builder: (context) {
          final authCubit = context.read<AuthCubit>();
          final appRouter = AppRouter(authCubit);
          
          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) => BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) => MaterialApp.router(
                title: Env.get('APP_NAME') ?? 'MyFlutterStarter',
                theme: ThemeConfig.light,
                darkTheme: ThemeConfig.dark,
                themeMode: themeMode,
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                routerConfig: appRouter.router,
              ),
            ),
          );
        },
      ),
    );
  }
}
