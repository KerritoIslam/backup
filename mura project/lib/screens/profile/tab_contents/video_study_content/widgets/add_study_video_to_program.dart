import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/text_display.dart';

class AddStudyVideoToProgramDialog extends StatefulWidget {
  const AddStudyVideoToProgramDialog(
      {super.key,
      required this.programsList,
      required this.currentUserId,
      this.isStudys = false,
      required this.onSaveTap,
      required this.onCancelTap});

  final List<Program> programsList;
  final String currentUserId;
  final bool isStudys;
  final Function(List<Program>) onSaveTap;
  final VoidCallback onCancelTap;

  @override
  State<AddStudyVideoToProgramDialog> createState() => _AddStudyVideoToProgramDialogState();
}

class _AddStudyVideoToProgramDialogState extends State<AddStudyVideoToProgramDialog> {
  List<String> _selected = [];
  late Database database;

  @override
  Widget build(BuildContext context) {
    return widget.programsList.isEmpty
        ? Center(child: TextDisplay(text: AppLanguage.youHaveNoPrograms))
        : Column(children: [
            Expanded(
                child: Center(
                    child: TextDisplay(
              text: AppLanguage.addToProgram,
              fontSize: FontSize.xlarge,
              fontWeight: FontWeight.bold,
            ))),
            Expanded(
                flex: 3,
                child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.SLIM_MARGIN),
                    child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: widget.programsList.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, childAspectRatio: 5),
                        itemBuilder: (context, index) {
                          return Padding(
                              padding: EdgeInsets.all(Dimensions.THIN_MARGIN),
                              child: Row(children: [
                                MuraCheckbox(
                                    checked: _selected.contains(widget.programsList[index].id),
                                    onChanged: () {
                                      setState(() {
                                        if (_selected.contains(widget.programsList[index].id)) {
                                          _selected.removeWhere(
                                              (e) => e == widget.programsList[index].id);
                                        } else {
                                          _selected.add(widget.programsList[index].id!);
                                        }
                                      });
                                    },
                                    type: CheckboxType.square),
                                sp.Space(spacing: sp.Spacing.small),
                                Expanded(
                                    child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: TextDisplay(
                                    text: widget.programsList[index].title,
                                    fontSize: FontSize.large,
                                  ),
                                ))
                              ]));
                        }))),
            Expanded(
                child: Padding(
                    padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                    child: Row(children: [
                      Expanded(
                          child: BaseButton(
                              text: AppLanguage.add,
                              onTap: () {
                                widget.onSaveTap(widget.programsList
                                    .where((program) => _selected.contains(program.id))
                                    .toList());
                              })),
                      sp.Space(
                        spacing: sp.Spacing.small,
                      ),
                      Expanded(child: CancelButton(onTap: () {
                        setState(() => _selected = []);
                        widget.onCancelTap();
                      }))
                    ])))
          ]);
  }
}
