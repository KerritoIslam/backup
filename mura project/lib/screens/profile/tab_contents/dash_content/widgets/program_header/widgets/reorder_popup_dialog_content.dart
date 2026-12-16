import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramReorderPopupDialogContent extends StatefulWidget {
  const ProgramReorderPopupDialogContent({
    super.key,
    required this.programsList,
    required this.seshList,
    this.isSesh = false,
  });

  final List<Program> programsList;
  final List<Sesh> seshList;
  final bool isSesh;

  @override
  State<ProgramReorderPopupDialogContent> createState() => _ProgramReorderPopupDialogContentState();
}

class _ProgramReorderPopupDialogContentState extends State<ProgramReorderPopupDialogContent> {
  List<dynamic> _dataList = [];

  @override
  void initState() {
    _dataList = widget.isSesh ? widget.seshList : widget.programsList;
    _dataList.sort((a, b) => a.rank.compareTo(b.rank));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    UserModel userModel = UserModel.of(context);
    Database database = Database(userId: userModel.userId);
    return Padding(
      padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
      child: Column(
        children: [
          TextDisplay(
            text: widget.isSesh ? AppLanguage.reorderSeshes : AppLanguage.reorderPrograms,
            fontSize: FontSize.cardTitle,
            fontWeight: FontWeight.bold,
          ),
          Space(),
          Expanded(
            child: ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: true,
              itemCount: _dataList.length,
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  if (oldIndex < newIndex) {
                    newIndex -= 1;
                  }
                  final item = _dataList.removeAt(oldIndex);
                  _dataList.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                return ListTile(
                    key: Key('$index'),
                    trailing: Icon(Icons.drag_indicator_outlined),
                    title: Text(_dataList[index].title),
                  );
              },
            )
          ),
          Row(
            children: [
              Expanded(
                child: SaveButton(
                  onTap: () => database.reorderUserSeshProgramsList(_dataList.map<String>((e) => e.id!).toList(), widget.isSesh)
                    .then((value) => Navigator.pop(context))
                ),
              ),
              Space(),
              Expanded(
                child: CancelButton(
                  onTap: () => Navigator.pop(context),
                ),
              )
            ]
          )
        ]
      )
    );
  }
}