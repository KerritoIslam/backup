import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';

class PadNote {
  String noteId;
  String title;
  String userId;
  DateTime? updateDate;
  DateTime? lastSavedDate;
  String? lastsavedMessageId;
  bool isLocked;
  List<NoteContent> notes;

  PadNote(
      {this.noteId = "",
      required this.userId,
      required this.title,
      required this.updateDate,
      this.lastSavedDate,
      this.lastsavedMessageId,
      this.isLocked = false,
      required this.notes});

  factory PadNote.fromMap(Map<String, dynamic> json) {
    List<NoteContent> notesList = (json[AppConstants.notes] as List? ?? [])
        .map((e) => NoteContent.fromMap(e))
        .followedBy([NoteContent(text: "")]).toList();
    return PadNote(
        noteId: json[AppConstants.id] ?? "",
        userId: json[AppConstants.userId] ?? "",
        lastSavedDate: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.lastSeen]),
        lastsavedMessageId: json[AppConstants.lastMessage],
        updateDate: DatabaseCleaningMethods.getDateTimeForFromMap(
            json[AppConstants.updateUtcDateTime]),
        title: json[AppConstants.title] ?? "",
        isLocked: json[AppConstants.isLocked] ?? false,
        notes: notesList);
  }

  Map<String, dynamic> toMap() {
    if (notes.isNotEmpty && notes.last.text.isEmpty) notes.removeLast();
    return {
      AppConstants.id: noteId,
      AppConstants.userId: userId,
      AppConstants.updateUtcDateTime: updateDate,
      AppConstants.title: title,
      AppConstants.lastSeen: lastSavedDate,
      AppConstants.lastMessage: lastsavedMessageId,
      AppConstants.isLocked: isLocked,
      AppConstants.notes: notes.map((e) => e.toMap()).toList()
    };
  }

  void addNote(NoteContent note) => notes.add(note);

  void removeNote(NoteContent note) => notes.remove(note);

  int indexOf(NoteContent note) => notes.indexOf(note);

  List<Map<String, dynamic>> notesToMap() {
    if (notes.last.text.isEmpty) notes.removeLast();
    return notes.map((e) => e.toMap()).toList();
  }

  bool hasUpdatedSinceLastSave() {
    if (updateDate == null) return true;
    return lastSavedDate?.isBefore(updateDate!) ?? true;
  }

  String notesListToString() => notes.map((e) => e.text).join("\n").trim();
}

class NoteContent {
  String text;
  bool isStarred;

  NoteContent({required this.text, this.isStarred = false});

  factory NoteContent.fromMap(Map<String, dynamic> json) => NoteContent(
      text: json[AppConstants.text] ?? "",
      isStarred: json[AppConstants.isStarred] ?? false);

  Map<String, dynamic> toMap() =>
      {AppConstants.text: text, AppConstants.isStarred: isStarred};
}
