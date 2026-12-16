import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mura/controllers/firebase/cleaning_methods.dart';
import 'package:mura/objects/sesh_program.dart';

Future<Program> getProgram(programId, database) async {
  DocumentSnapshot progSnap = await database.downloadProgram(programId);
  Map<String, dynamic> rawProgramData = DatabaseCleaningMethods.purifyDatabaseSnapshot(progSnap);
  return Program.fromMap(rawProgramData);
}