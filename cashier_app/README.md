# Cashier App

A modern Flutter application for managing cashier operations with Firebase backend.

## 🚀 Features

- **Authentication**: Secure user authentication with Firebase Auth
- **Inventory Management**: Track stock levels and item details
- **Sales Tracking**: Monitor income and sales statistics
- **Client Management**: Manage customer information and transactions
- **Real-time Updates**: Live data synchronization with Firestore
- **Responsive Design**: Works on multiple screen sizes
- **Dark/Light Theme**: Automatic theme switching based on system preference

## 📱 Screenshots

[Add screenshots here]

## 🏗️ Project Structure

```
lib/
├── core/                          # Core application code
│   ├── app/                       # App-level configuration
│   │   └── app_wrapper.dart       # Main app wrapper
│   ├── constants/                 # App constants
│   │   └── app_constants.dart     # Centralized constants
│   ├── models/                    # Data models
│   │   ├── app_user.dart          # User model
│   │   ├── item.dart              # Item model
│   │   └── navigation_item.dart   # Navigation model
│   ├── services/                  # Business logic services
│   │   └── auth_service.dart      # Authentication service
│   ├── utils/                     # Utility classes
│   │   ├── error_handler.dart     # Error handling utilities
│   │   └── validators.dart        # Form validation utilities
│   └── widgets/                   # Reusable widgets
│       └── loading_widget.dart    # Loading components
├── features/                      # Feature-based modules
│   ├── auth/                      # Authentication feature
│   │   └── presentation/
│   │       └── pages/
│   │           ├── login_page.dart
│   │           └── register_page.dart
│   ├── inventory/                 # Inventory management
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── sales/                     # Sales tracking
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── reports/                   # Reporting and analytics
│       ├── data/
│       ├── domain/
│       └── presentation/
├── shared/                        # Shared components
│   ├── widgets/                   # Shared UI components
│   └── services/                  # Shared services
└── main.dart                      # App entry point
```

## 🛠️ Architecture

This project follows **Clean Architecture** principles with the following layers:

### Presentation Layer
- **Pages**: UI screens and widgets
- **Widgets**: Reusable UI components
- **Controllers**: State management and business logic

### Domain Layer
- **Models**: Business entities and data models
- **Services**: Business logic and use cases
- **Repositories**: Data access interfaces

### Data Layer
- **Repositories**: Data access implementations
- **Data Sources**: Firebase, local storage, etc.
- **Models**: Data transfer objects

## 📦 Dependencies

### Core Dependencies
- **Flutter**: UI framework
- **Firebase**: Backend services
  - `firebase_core`: Firebase initialization
  - `firebase_auth`: User authentication
  - `cloud_firestore`: Database
  - `firebase_storage`: File storage

### State Management
- **Provider**: State management solution

### UI/UX
- **Google Fonts**: Typography
- **Material Design**: UI components

### Utilities
- **Shared Preferences**: Local storage
- **URL Launcher**: External links
- **File Picker**: File selection

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- Firebase project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/cashier_app.git
   cd cashier_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project
   - Add your `google-services.json` to `android/app/`
   - Add your `GoogleService-Info.plist` to `ios/Runner/`

4. **Run the app**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### Environment Setup
1. Create a `.env` file in the root directory
2. Add your Firebase configuration:
   ```
   FIREBASE_API_KEY=your_api_key
   FIREBASE_PROJECT_ID=your_project_id
   ```

### Build Configuration
- **Android**: Minimum SDK 23, Target SDK 35
- **iOS**: iOS 12.0 or higher
- **Web**: Modern browsers with ES6 support

## 📊 Performance Optimizations

### Code Quality
- **Null Safety**: Full null safety implementation
- **Const Constructors**: Immutable widgets where possible
- **Efficient Builders**: Optimized widget rebuilds
- **Memory Management**: Proper disposal of controllers and streams

### UI Performance
- **Lazy Loading**: Images and data loaded on demand
- **Caching**: Local storage for frequently accessed data
- **Optimized Lists**: Efficient list rendering with proper keys
- **Image Optimization**: Compressed and cached images

### Network Performance
- **Batch Operations**: Grouped Firestore operations
- **Offline Support**: Local data caching
- **Connection Handling**: Graceful offline/online transitions

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## 📱 Platform Support

- ✅ Android (API 23+)
- ✅ iOS (12.0+)
- ✅ Web
- ✅ Windows (experimental)
- ✅ macOS (experimental)
- ✅ Linux (experimental)

## 🔒 Security

- **Authentication**: Secure Firebase Auth implementation
- **Data Validation**: Input validation and sanitization
- **Error Handling**: Secure error messages
- **Network Security**: HTTPS-only communication

## 📈 Analytics

The app includes Firebase Analytics for:
- User engagement tracking
- Feature usage analytics
- Performance monitoring
- Crash reporting

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style
- Follow Dart/Flutter style guide
- Use meaningful variable and function names
- Add comments for complex logic
- Write unit tests for new features

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase team for the backend services
- Material Design team for the design system
- All contributors and maintainers

## 📞 Support

For support, email support@cashierapp.com or create an issue in the repository.

## 🔄 Changelog

### Version 1.0.0
- Initial release
- Basic cashier functionality
- Firebase integration
- Modern UI design

---

**Made with ❤️ using Flutter**
