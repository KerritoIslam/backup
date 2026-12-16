import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';

Future<void> updateLink(
    dynamic seshProgram,
    TextEditingController linkTextEditingController,
    Function(dynamic seshProgram) onChanged,BuildContext context) async {
  String title = seshProgram.title;
  if (linkTextEditingController.text != "" &&
      isLink(linkTextEditingController.text)) {
    String programName;
    String link;
    programName = title.replaceAll(RegExp(r'\s+'), ' ').trim();
    link = programName.isNotEmpty
        ? '${AppLanguage.virtualMuraFit}/$programName'
        : AppLanguage.virtualMuraFit;
    linkTextEditingController.text = link.replaceAll(' ', '-').toLowerCase();
    bool nameExist = await _checkLinkExists(programName.replaceAll(' ', '-').toLowerCase());
    if (title.isNotEmpty && nameExist) {
      String tempLink = link;
      int count = 2;
      while (nameExist) {
        tempLink = link + count.toString();
        programName = programName + count.toString();
        nameExist = await _checkLinkExists(programName.replaceAll(' ', '-').toLowerCase());
        count++;
      }
      link = tempLink;
      linkTextEditingController.text = link.replaceAll(' ', '-').toLowerCase();
    }
    seshProgram.virtualShortenedLink = programName.replaceAll(' ', '-').toLowerCase();
    AppMethods.showToast(context, message: AppLanguage.customVirtualLinkCreated);
    onChanged(seshProgram);
  }
}

Future<bool> _checkLinkExists(String programName) async {
  Database database = Database();
  bool exist = await database.isTitleAlreadyUsed(programName);
  return exist;
}

bool isLink(String text) {
  RegExp linkPattern = RegExp(
    r'^(http:\/\/www\.|https:\/\/www\.|http:\/\/|https:\/\/)?[a-z0-9]+([\-\.]{1}[a-z0-9]+)*\.[a-z]{2,5}(:[0-9]{1,5})?(\/.*)?$',
    caseSensitive: false,
    multiLine: false,
  );
  return linkPattern.hasMatch(text);
}
