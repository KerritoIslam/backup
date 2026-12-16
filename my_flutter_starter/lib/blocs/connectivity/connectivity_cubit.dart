import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'connectivity_state.dart';
import '../../utils/logger.dart';

/// BLoC to monitor network connectivity
class ConnectivityCubit extends Cubit<ConnectivityState> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  ConnectivityCubit() : super(ConnectivityInitial()) {
    _init();
  }

  Future<void> _init() async {
    // Check initial connectivity
    final result = await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);

    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
      onError: (error) {
        AppLogger.error('Connectivity error', error);
      },
    );
  }

  void _updateConnectionStatus(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
        AppLogger.info('Connected to WiFi');
        emit(const ConnectivityOnline('wifi'));
        break;
      case ConnectivityResult.mobile:
        AppLogger.info('Connected to Mobile Data');
        emit(const ConnectivityOnline('mobile'));
        break;
      case ConnectivityResult.ethernet:
        AppLogger.info('Connected to Ethernet');
        emit(const ConnectivityOnline('ethernet'));
        break;
      case ConnectivityResult.none:
        AppLogger.warning('No internet connection');
        emit(ConnectivityOffline());
        break;
      default:
        emit(ConnectivityOffline());
    }
  }

  bool get isOnline => state is ConnectivityOnline;
  bool get isOffline => state is ConnectivityOffline;

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
