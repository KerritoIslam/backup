enum NotificationType { acceptDecline, confirm, simple }

extension NotificationTypeExtension on NotificationType {
  static NotificationType? getNotificationTypeByName(String? name) {
    Iterable<NotificationType> matches =
        NotificationType.values.where((value) => value.name == name);
    if (matches.isEmpty) {
      return null;
    } else {
      return matches.first;
    }
  }
}
