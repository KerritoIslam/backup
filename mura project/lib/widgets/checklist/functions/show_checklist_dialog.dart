import 'package:mura/widgets/checklist/checklist_dialog.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';

void showCheckListDialog(context, checklistModel) => AppDialog.glassDialog(context, content: ChecklistDialog(checklistModel: checklistModel,));
