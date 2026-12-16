enum NotificationAction {
  goToProgram,
  goToSesh,
  clientApproveProgramPlan,
  clientDeclineProgramPlan,
  acceptMotivatorInvite,
  declineMotivatorInvite,
  confirmMotivator,
  acceptBelieverInvite,
  declineBelieverInvite,
  goToProfile,
  openCallerVaudeolog,
  openReceiverVaudeoLog,
}

extension NotificationActionExtension on NotificationAction {
  static NotificationAction? getNotificationActionByName(String? name) {
    Iterable<NotificationAction> matches =
        NotificationAction.values.where((value) => value.name == name);
    if (matches.isEmpty) {
      return null;
    } else {
      return matches.first;
    }
  }
}

enum NotificationAcceptDeclineStatus{
  accepted,
  declined,
}

extension NotificationAcceptDeclineStatusExtension on NotificationAcceptDeclineStatus {
  static NotificationAcceptDeclineStatus? getNotificationAcceptDeclineStatusByName(String? name) {
    Iterable<NotificationAcceptDeclineStatus> matches = NotificationAcceptDeclineStatus.values.where((value) => value.name == name);
    if (matches.isEmpty) {
      return null;
    } else {
      return matches.first;
    } 
  }
}