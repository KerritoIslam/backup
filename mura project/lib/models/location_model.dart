import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:geolocator/geolocator.dart';

class LocationModel extends Model {
    static LocationModel of(BuildContext context, {bool listen = true}) =>
      ScopedModel.of<LocationModel>(context, rebuildOnChange: listen);

    Position? _currentPosition;
    // StreamSubscription? _serviceStream;
    // StreamSubscription? _locationStream;

    Position? get currentPosition => _currentPosition;

    LocationModel() {
      _initModel();
    }

    _initModel() async {
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if(isServiceEnabled) _subscribeToLocationStream();
      Geolocator.getServiceStatusStream().listen((ServiceStatus event) {
        if(event == ServiceStatus.enabled){
          _subscribeToLocationStream();
        }
      });
    }

    _subscribeToLocationStream(){
      Geolocator.getPositionStream(locationSettings: LocationSettings(accuracy: LocationAccuracy.low)).listen((event) {
        _currentPosition = event;
      });
    }
}