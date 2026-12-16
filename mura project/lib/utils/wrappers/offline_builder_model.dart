import 'package:flutter/material.dart';
import 'package:flutter_offline/flutter_offline.dart';
import 'package:scoped_model/scoped_model.dart';

class OfflineBuilderModel extends Model {
  static OfflineBuilderModel of(BuildContext context, {bool listen = true}) =>
      ScopedModel.of<OfflineBuilderModel>(context, rebuildOnChange: listen);

  ConnectivityResult _connectivityResult = ConnectivityResult.none;
  bool _firstTime = true;

  ConnectivityResult get connectivityResult => _connectivityResult;
  bool get firstTime {
    _firstTime = !_firstTime;
    return !_firstTime;
  }

  set setConnectivityResult(ConnectivityResult value) {
    _connectivityResult = value;
    notifyListeners();
  }

  set setFirstTime(bool value) {
    _firstTime = value;
    notifyListeners();
  }
}
