class AppConstants {
  // App Information
  static const String appName = 'Cashier';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections
  static const String rolesCollection = 'roles';
  static const String itemsCollection = 'items';
  static const String clientsCollection = 'clients';
  static const String statesCollection = 'states';
  
  // Route Names
  static const String homeRoute = '/home';
  static const String loadingRoute = '/';
  static const String incomeRoute = '/income';
  static const String stockRoute = '/stock';
  static const String addItemRoute = '/stock/additem';
  static const String outcomeRoute = '/clients/outcome';
  static const String printRoute = '/print';
  static const String pickingRoute = '/picking';
  static const String pricingRoute = '/clients/pricing';
  static const String clientsRoute = '/clients';
  static const String statsRoute = '/stats';
  static const String otherHistoryRoute = '/stats/otherhistory';
  static const String historyRoute = '/stats/history';
  static const String personalHistoryRoute = '/stats/personalhistory';
  static const String controleRoute = '/stats/controle';
  
  // Validation
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 0.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
} 