import 'package:mura/miscellaneous/constants/app_constants.dart';

class ChatRoom {
  ChatRoom({
    required this.chatId,
    required this.title,
    required this.hasTitle,
    required this.author,
    this.combinedId,
    required this.participants,
    required this.isGroupChat,
    required this.isMuraChat,
  });
  String title;
  bool hasTitle;
  String chatId;
  String author;
  String? combinedId;
  List<String> participants;
  bool isGroupChat;
  bool isMuraChat;

  factory ChatRoom.fromMap(Map<String, dynamic> json) {
    List participantsList = json[AppConstants.participantIds] ?? [];
    String title = json[AppConstants.title] ?? "";
    bool hasTitle = !title.startsWith('@@-~-@@:');
    title = title.replaceAll('@@-~-@@:', '');
    return ChatRoom(
        chatId: json[AppConstants.id] ?? "",
        title: title,
        hasTitle: hasTitle,
        combinedId: json[AppConstants.combinedId],
        author: json[AppConstants.authorId] ?? "",
        participants: participantsList.map((e) => e.toString()).toList(),
        isGroupChat: json[AppConstants.isGroupChat] ?? false,
        isMuraChat: json[AppConstants.isMuraChat] ?? false);
  }

  Map<String, dynamic> toMap(bool isSeshProgram) => {
      AppConstants.title: title,
      AppConstants.authorId: author,
      AppConstants.participantIds: participants,
      AppConstants.isGroupChat: isGroupChat,
      if (!isSeshProgram) AppConstants.isMuraChat: isMuraChat,
      if (!isSeshProgram) AppConstants.combinedId: combinedId
    };
  
  String? getChatOtherUser(String userId) {
    if (combinedId != null) return combinedId;
    if (isGroupChat) return null;
    Iterable<String> otherParticipant = participants.where((id) => id != userId);
    if (otherParticipant.isEmpty) return null;
    return otherParticipant.first;
  }

  bool get chatContainsAuthor => participants.contains(author);
}
