import 'package:geoflutterfire3/geoflutterfire3.dart';

class ObjectComparer {
  ObjectComparer({required this.oldObject, required this.newObject}) {
    allKeys = _getAllUniqueKeys();
  }

  Map<String, dynamic> oldObject;
  Map<String, dynamic> newObject;
  Set<String> allKeys = {};
  final List<String> _changedProperties = [];

  List<String> getChangedProperties() {
    _compareEachValue();
    return _changedProperties;
  }

  Set<String> _getAllUniqueKeys() => <String>{}
    ..addAll(oldObject.keys)
    ..addAll(newObject.keys);

  void _compareEachValue() {
    for (String key in allKeys) {
      if (!oldObject.containsKey(key)) {
        _addKeyToChangedProperties(key);
      } else if (!newObject.containsKey(key)) {
        _addKeyToChangedProperties(key);
      } else if (oldObject[key] != newObject[key]) {
        dynamic oldValue = oldObject[key];
        dynamic newValue = newObject[key];
        if (oldValue is Map<String, dynamic> && newValue is Map<String, dynamic>) {
          if (!_checkForMapEquality(oldValue, newValue)) {
            _addKeyToChangedProperties(key);
          }
        } else if (oldValue is List && newValue is List) {
          if (!_checkForListEquality(oldValue, newValue)) {
            _addKeyToChangedProperties(key);
          }
        } else if (oldValue is DateTime && newValue is DateTime) {
          if (!_checkForDateTimeEquality(oldValue, newValue)) {
            _addKeyToChangedProperties(key);
          }
        } else if (oldValue is GeoFirePoint && newValue is GeoFirePoint) {
          if (!_checkForLocationEquality(oldValue, newValue)) {
            _addKeyToChangedProperties(key);
          }
        } else {
          _addKeyToChangedProperties(key);
        }
      }
    }
  }

  void _addKeyToChangedProperties(String key) => _changedProperties.add(key);

  bool _checkForMapEquality(Map<String, dynamic> oldValue, Map<String, dynamic> newValue) {
    ObjectComparer nestedComparer = ObjectComparer(oldObject: oldValue, newObject: newValue);
    List<String> nestedChanges = nestedComparer.getChangedProperties();
    return nestedChanges.isEmpty;
  }

  bool _checkForListEquality(List oldValue, List newValue) {
    if (oldValue.length == newValue.length) {
      for (int i = 0; i < oldValue.length; i++) {
        dynamic oldInner = oldValue[i];
        dynamic newInner = newValue[i];
        if (oldInner is Map<String, dynamic> && newInner is Map<String, dynamic>) {
          if (!_checkForMapEquality(oldInner, newInner)) {
            return false;
          }
        } else if (oldInner is List && newInner is List) {
          if (!_checkForListEquality(oldInner, newInner)) {
            return false;
          }
        } else if (oldInner is DateTime && newInner is DateTime) {
          if (!_checkForDateTimeEquality(oldInner, newInner)) {
            return false;
          }
        } else {
          if (oldInner != newInner) {
            return false;
          }
        }
      }
    }
    return true;
  }

  bool _checkForLocationEquality(GeoFirePoint oldValue, GeoFirePoint newValue) {
    return oldValue.latitude == newValue.latitude && newValue.longitude == newValue.longitude;
  }

  bool _checkForDateTimeEquality(DateTime oldValue, DateTime newValue) =>
      oldValue.compareTo(newValue) == 0;
}
