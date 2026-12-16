import 'package:get_it/get_it.dart';
import 'package:cashier/services/auth.dart';
import 'package:cashier/services/clientdatabase.dart';
import 'package:cashier/services/itemsdatabase.dart';
import 'package:cashier/services/rolesdatabase.dart';
import 'package:cashier/services/statedatabase.dart';
import 'package:cashier/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:cashier/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cashier/features/auth/domain/repositories/auth_repository.dart';
import 'package:cashier/features/auth/application/bloc/auth_bloc.dart';
import 'package:cashier/features/clients/application/bloc/clients_bloc.dart';
import 'package:cashier/features/items/data/datasources/items_remote_datasource.dart';
import 'package:cashier/features/items/data/repositories/items_repository_impl.dart';
import 'package:cashier/features/items/domain/repositories/items_repository.dart';
import 'package:cashier/features/items/application/bloc/items_bloc.dart';
import 'package:cashier/features/income/data/datasources/income_remote_datasource.dart';
import 'package:cashier/features/income/data/repositories/income_repository_impl.dart';
import 'package:cashier/features/income/domain/repositories/income_repository.dart';
import 'package:cashier/features/income/application/bloc/income_bloc.dart';
import 'package:cashier/features/outcome/data/datasources/outcome_remote_datasource.dart';
import 'package:cashier/features/outcome/data/repositories/outcome_repository_impl.dart';
import 'package:cashier/features/outcome/domain/repositories/outcome_repository.dart';
import 'package:cashier/features/outcome/application/bloc/outcome_bloc.dart';
import 'package:cashier/features/stock/data/datasources/stock_remote_datasource.dart';
import 'package:cashier/features/stock/data/repositories/stock_repository_impl.dart';
import 'package:cashier/features/stock/domain/repositories/stock_repository.dart';
import 'package:cashier/features/stock/application/bloc/stock_bloc.dart';
import 'package:cashier/features/clients/data/datasources/clients_remote_datasource.dart';
import 'package:cashier/features/clients/data/repositories/clients_repository_impl.dart';
import 'package:cashier/features/clients/domain/repositories/clients_repository.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  print('=== SETTING UP LOCATOR ===');
  
  // Legacy services (keeping for backward compatibility)
  print('=== REGISTERING LEGACY SERVICES ===');
  locator
    ..registerLazySingleton<AuthService>(() => AuthService())
    ..registerLazySingleton<ClientDataBaseService>(() => ClientDataBaseService())
    ..registerLazySingleton<DatabaseService>(() => DatabaseService());

  // Auth feature
  print('=== REGISTERING AUTH SERVICES ===');
  locator.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl());
  locator.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(locator()));
  locator.registerFactory<AuthBloc>(() => AuthBloc(locator()));

  // Clients feature
  print('=== REGISTERING CLIENTS SERVICES ===');
  locator.registerLazySingleton<ClientsRemoteDataSource>(() => ClientsRemoteDataSourceImpl());
  locator.registerLazySingleton<ClientsRepository>(() => ClientsRepositoryImpl(locator()));
  locator.registerFactory<ClientsBloc>(() => ClientsBloc(locator()));

  // Items feature
  print('=== REGISTERING ITEMS SERVICES ===');
  locator.registerLazySingleton<ItemsRemoteDataSource>(() => ItemsRemoteDataSourceImpl());
  locator.registerLazySingleton<ItemsRepository>(() => ItemsRepositoryImpl(locator()));
  locator.registerFactory<ItemsBloc>(() => ItemsBloc(locator()));

  // Income feature
  print('=== REGISTERING INCOME SERVICES ===');
  locator.registerLazySingleton<IncomeRemoteDataSource>(() => IncomeRemoteDataSourceImpl());
  locator.registerLazySingleton<IncomeRepository>(() => IncomeRepositoryImpl(locator()));
  locator.registerFactory<IncomeBloc>(() => IncomeBloc(locator()));

  // Outcome feature
  print('=== REGISTERING OUTCOME SERVICES ===');
  locator.registerLazySingleton<OutcomeRemoteDataSource>(() => OutcomeRemoteDataSourceImpl());
  locator.registerLazySingleton<OutcomeRepository>(() => OutcomeRepositoryImpl(locator()));
  locator.registerFactory<OutcomeBloc>(() => OutcomeBloc());

  // Stock feature
  print('=== REGISTERING STOCK SERVICES ===');
  locator.registerLazySingleton<StockRemoteDataSource>(() => StockRemoteDataSourceImpl());
  locator.registerLazySingleton<StockRepository>(() => StockRepositoryImpl(locator()));
  locator.registerFactory<StockBloc>(() => StockBloc());
  
  print('=== LOCATOR SETUP COMPLETE ===');
} 