import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/features/auth/application/bloc/auth_bloc.dart';
import 'package:cashier/features/auth/application/bloc/auth_state.dart';
import 'package:cashier/features/auth/application/pages/auth_page.dart';
import 'package:cashier/features/home/application/pages/home.dart';
import 'package:cashier/features/home/application/pages/loading.dart';
import 'package:cashier/features/income/application/pages/income.dart';
import 'package:cashier/features/stock/application/pages/stock.dart';
import 'package:cashier/features/items/application/pages/add_items.dart';
import 'package:cashier/features/outcome/application/pages/outcome.dart';
import 'package:cashier/features/outcome/application/pages/printing.dart';
import 'package:cashier/features/outcome/application/pages/picking.dart';
import 'package:cashier/features/outcome/application/pages/pricing.dart';
import 'package:cashier/features/clients/application/pages/clients_page.dart';
import 'package:cashier/features/clients/application/bloc/clients_bloc.dart';
import 'package:cashier/features/stats/application/pages/stats.dart';
import 'package:cashier/features/stats/application/pages/other_history.dart';
import 'package:cashier/features/stats/application/pages/history.dart';
import 'package:cashier/features/stats/application/pages/personal_history.dart';
import 'package:cashier/features/stats/application/pages/controle.dart';
import 'package:cashier/core/app/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/core/di/locator.dart';

class AppWrapper extends StatelessWidget {
   AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        } else if (state is Authenticated) {
          // Convert UserEntity to AppUser for compatibility
          final appUser = AppUser(
            uid: state.user.uid,
            name: state.user.name,
            role: state.user.role,
            date: state.user.date != null ? Timestamp.fromDate(state.user.date!) : null,
            totalIncome: state.user.totalIncome,
          );
          return MyApp(user: appUser);
        } else if (state is Unauthenticated) {
          return const AuthPage();
        } else if (state is AuthError) {
          return const AuthPage();
        } else {
          return const AuthPage();
        }
      },
    );
  }
}

class MyApp extends StatefulWidget {
  final AppUser user;
  const MyApp({super.key, required this.user});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cashier',
      initialRoute: '/home',
      onGenerateRoute: (settings) {
        // Handle home route specifically to pass the user
        if (settings.name == '/home') {
          return MaterialPageRoute(
            builder: (_) => Home(user: widget.user),
          );
        }
        
        // Handle routes that need BLoC providers
        if (settings.name == '/clients' || settings.name == '/clients/add' || settings.name == '/clients/outcome') {
          final route = AppRouter.generateRoute(settings);
          if (route is MaterialPageRoute) {
            return MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (context) => locator<ClientsBloc>(),
                child: route.builder(context),
              ),
              settings: settings, // Preserve the original settings with arguments
            );
          }
        }
        return AppRouter.generateRoute(settings);
      },
    );
  }
} 