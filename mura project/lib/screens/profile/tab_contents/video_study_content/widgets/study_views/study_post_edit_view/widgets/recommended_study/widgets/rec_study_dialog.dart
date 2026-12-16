import 'package:flutter/material.dart';
import 'package:mura/objects/video_study.dart';
import 'package:mura/widgets/add_study_dialog/add_study_dialog.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

void recommendedStudysDialog(
  BuildContext context,
  Function(StudyPost) onStudyTap,
  StudyPost post,
  List<StudyPost>? allUserStudys
) => 
  AppDialog.glassDialog(
    context, 
    roundTop: false,
    roundBottom: false,
    height: DialogPopUpHeight.large,
    content: AddStudysDialog(
        onStudyTap: onStudyTap,
        selectedAllStudys: allUserStudys?.where((study) => post.recommendedStudys!.contains(study.id!)).toList() ?? [],
            allUserStudys: allUserStudys?.where((study) => !study.isDraft).toList()
    )
  );