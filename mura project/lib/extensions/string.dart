extension StringExtension on String {
  bool get isBlank => trim().isEmpty;
  bool get isNotBlank => !isBlank;
  String get plural {
    if (substring(length - 1) == 's') {
      return "${this}es";
    } else if (substring(length - 1) == 'y') {
      return "${substring(0, (length - 1))}ies";
    } else {
      return "${this}s";
    }
  }

  String get capitalized => "${this[0].toUpperCase()}${substring(1)}";
}
