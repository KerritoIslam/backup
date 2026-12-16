import 'package:logger/logger.dart';

/// Centralized logging utility
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static final Logger _loggerNoStack = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );

  /// Log debug message
  static void debug(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  /// Log info message
  static void info(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _loggerNoStack.i(message, error: error, stackTrace: stackTrace);
  }

  /// Log warning message
  static void warning(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  /// Log error message
  static void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Log fatal/critical error
  static void fatal(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Log GraphQL query
  static void graphqlQuery(String query, Map<String, dynamic>? variables) {
    _loggerNoStack.i('GraphQL Query:\n$query\nVariables: $variables');
  }

  /// Log GraphQL mutation
  static void graphqlMutation(String mutation, Map<String, dynamic>? variables) {
    _loggerNoStack.i('GraphQL Mutation:\n$mutation\nVariables: $variables');
  }

  /// Log GraphQL response
  static void graphqlResponse(dynamic data) {
    _loggerNoStack.i('GraphQL Response:\n$data');
  }

  /// Log GraphQL error
  static void graphqlError(dynamic error) {
    _logger.e('GraphQL Error:\n$error');
  }

  /// Log network request
  static void networkRequest(String method, String url, {Map<String, dynamic>? data}) {
    _loggerNoStack.i('$method $url\nData: $data');
  }

  /// Log network response
  static void networkResponse(int statusCode, dynamic data) {
    _loggerNoStack.i('Response $statusCode:\n$data');
  }

  /// Log auth event
  static void auth(String event, {dynamic data}) {
    _loggerNoStack.i('Auth Event: $event\nData: $data');
  }

  /// Log navigation event
  static void navigation(String route, {dynamic arguments}) {
    _loggerNoStack.i('Navigation: $route\nArguments: $arguments');
  }
}
