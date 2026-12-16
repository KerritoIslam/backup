# Cashier App - Three-Layer Architecture

## Overview

The project has been reorganized into a clean three-layer architecture following Domain-Driven Design (DDD) principles. Each feature is organized into its own folder with three layers: **Data**, **Domain**, and **Application**.

## Architecture Structure

```
lib/
├── features/
│   ├── auth/                    # Authentication Feature
│   │   ├── data/               # Data Layer
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/             # Domain Layer
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository.dart
│   │   └── application/        # Application Layer
│   │       └── pages/
│   │           ├── auth_page.dart
│   │           ├── signin_page.dart
│   │           └── register_page.dart
│   ├── core/                   # Core Feature (Shared)
│   │   ├── domain/
│   │   │   └── entities/
│   │   │       ├── item_entity.dart
│   │   │       └── client_entity.dart
│   │   └── application/
│   │       └── widgets/
│   │           └── loading_widget.dart
│   ├── home/                   # Home Feature
│   │   ├── domain/
│   │   │   └── entities/
│   │   │       └── navigation_item_entity.dart
│   │   └── application/
│   │       ├── pages/
│   │       │   └── home_page.dart
│   │       └── widgets/
│   │           └── navigation_card.dart
│   ├── stock/                  # Stock Management Feature
│   ├── income/                 # Purchase Feature
│   ├── outcome/                # Sales Feature
│   └── stats/                  # Statistics Feature
└── main.dart
```

## Layer Responsibilities

### 1. Domain Layer
- **Entities**: Core business objects (e.g., `UserEntity`, `ItemEntity`)
- **Repositories**: Abstract interfaces defining data operations
- **Use Cases**: Business logic (to be added with BLoC)

### 2. Data Layer
- **Models**: Data transfer objects that extend entities
- **Datasources**: Concrete implementations for data access (Firebase, APIs)
- **Repository Implementations**: Concrete implementations of repository interfaces

### 3. Application Layer
- **Pages**: UI screens
- **Widgets**: Reusable UI components
- **BLoC/Cubit**: State management (to be added)

## Features to Complete

### 1. Stock Feature
```
lib/features/stock/
├── data/
│   ├── datasources/
│   │   └── stock_remote_datasource.dart
│   ├── models/
│   │   └── item_model.dart
│   └── repositories/
│       └── stock_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── item_entity.dart
│   └── repositories/
│       └── stock_repository.dart
└── application/
    ├── pages/
    │   ├── stock_page.dart
    │   └── add_item_page.dart
    └── widgets/
        └── item_card.dart
```

### 2. Income Feature (Purchase)
```
lib/features/income/
├── data/
│   ├── datasources/
│   │   └── income_remote_datasource.dart
│   ├── models/
│   │   └── purchase_model.dart
│   └── repositories/
│       └── income_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── purchase_entity.dart
│   └── repositories/
│       └── income_repository.dart
└── application/
    ├── pages/
    │   └── income_page.dart
    └── widgets/
        └── purchase_form.dart
```

### 3. Outcome Feature (Sales)
```
lib/features/outcome/
├── data/
│   ├── datasources/
│   │   ├── client_remote_datasource.dart
│   │   └── sale_remote_datasource.dart
│   ├── models/
│   │   ├── client_model.dart
│   │   └── sale_model.dart
│   └── repositories/
│       ├── client_repository_impl.dart
│       └── sale_repository_impl.dart
├── domain/
│   ├── entities/
│   │   ├── client_entity.dart
│   │   └── sale_entity.dart
│   └── repositories/
│       ├── client_repository.dart
│       └── sale_repository.dart
└── application/
    ├── pages/
    │   ├── clients_page.dart
    │   ├── outcome_page.dart
    │   ├── pricing_page.dart
    │   └── print_page.dart
    └── widgets/
        ├── client_card.dart
        └── sale_form.dart
```

### 4. Stats Feature
```
lib/features/stats/
├── data/
│   ├── datasources/
│   │   └── stats_remote_datasource.dart
│   ├── models/
│   │   └── history_model.dart
│   └── repositories/
│       └── stats_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── history_entity.dart
│   └── repositories/
│       └── stats_repository.dart
└── application/
    ├── pages/
    │   ├── stats_page.dart
    │   ├── history_page.dart
    │   ├── personal_history_page.dart
    │   └── other_history_page.dart
    └── widgets/
        └── history_card.dart
```

## BLoC Integration

To integrate BLoC for state management:

1. **Add BLoC dependencies** to `pubspec.yaml`:
```yaml
dependencies:
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
```

2. **Create BLoC structure** for each feature:
```
lib/features/auth/
├── application/
│   ├── bloc/
│   │   ├── auth_bloc.dart
│   │   ├── auth_event.dart
│   │   └── auth_state.dart
│   └── pages/
```

3. **Example BLoC implementation**:
```dart
// auth_event.dart
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;
  
  SignInRequested(this.email, this.password);
  
  @override
  List<Object?> get props => [email, password];
}

// auth_state.dart
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccess extends AuthState {
  final UserEntity user;
  AuthSuccess(this.user);
  
  @override
  List<Object?> get props => [user];
}
class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
  
  @override
  List<Object?> get props => [message];
}
```

## Dependency Injection

Consider using `get_it` for dependency injection:

```dart
// di/injection_container.dart
final sl = GetIt.instance;

Future<void> init() async {
  // Blocs
  sl.registerFactory(() => AuthBloc(sl()));
  
  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );
  
  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(),
  );
}
```

## Migration Steps

1. **Move existing files** to their new locations
2. **Update imports** throughout the codebase
3. **Create missing entities and repositories**
4. **Implement BLoC for state management**
5. **Add dependency injection**
6. **Update routing** to use new page locations

## Benefits

- **Separation of Concerns**: Clear boundaries between layers
- **Testability**: Easy to unit test each layer independently
- **Maintainability**: Code is organized and easy to navigate
- **Scalability**: Easy to add new features following the same pattern
- **BLoC Ready**: Architecture is prepared for BLoC integration 