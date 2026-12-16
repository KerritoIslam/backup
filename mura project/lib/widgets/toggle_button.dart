class ToggleButtonList {
  ToggleButtonList({required this.list});

  List<ToggleButton> list;

  void setValue(String key, bool newValue) => list.singleWhere((element) => element.key == key).value = newValue;

  bool getValue(String key) => list.singleWhere((element) => element.key == key).value;

  String getKeyByIndex(int index) => list[index].key;

  List<String> get getListKeys => list.map((e) => e.key).toList();
  
  List<String> get getListTexts => list.map((e) => e.text).toList();

  List<bool> get getListValues => list.map((e) => e.value).toList();
}

class ToggleButton {
  ToggleButton({required this.key, required this.text, required this.value});

  String key;
  String text;
  bool value;
}