import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/date_time.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/sesh_program.dart';

Future<void> writeInfoMessageToProgramChat(Program program, Database database, String message) async {
  ChatMessage newChat = ChatMessage(
    author: program.author, 
    content: message, 
    datetime: TimeStamp.now(),
    isInformationLine: true,
  );
  await database.uploadSeshProgramChatMessage(chatId: program.chatId!, message: newChat.toMap(), onDone: (docId) {});
}