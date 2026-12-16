import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/input_fields/dialog_input_field.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/tappables/tappable_container.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';

class ProgramBcastPopupDialogContent extends StatefulWidget {
  const ProgramBcastPopupDialogContent({
    super.key,
    required this.programsList,
    required this.seshList,
    required this.isSesh});

  final List<Program> programsList;
  final List<Sesh> seshList;
  final bool isSesh;

  @override
  State<ProgramBcastPopupDialogContent> createState() => _ProgramBcastPopupDialogContentState();
}

class _ProgramBcastPopupDialogContentState extends State<ProgramBcastPopupDialogContent> {
  List<String> _selectedIds = [];
  String _message = "";
  late final TextEditingController _messageController;

  @override
  void initState() {
    _messageController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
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
            text: widget.isSesh ? AppLanguage.bcastToSeshes : AppLanguage.bcastToPrograms,
            maxLines: 1,
            fontWeight: FontWeight.bold,
            overflow: TextOverflow.ellipsis,
            fontColor: FontColor.deepBlue,
            fontSize: FontSize.xlarge,
          ),
          Space(),
          Container(
            decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.thickWhiteBorder,
                  width: AppConstants.thickWhiteBorderWidth,
                ),
                borderRadius: BorderRadiusExtension.thickBorderRadius),
            child: DialogInputField(
              type: DialogInputType.string,
              controller: _messageController,
              noBorder: true,
              onChanged: (String value) => setState(() => _message = value),
              multiline: true,
              title: widget.isSesh ? AppLanguage.enterMessageToSeshParticipants : AppLanguage.enterMessageToProgramParticipants,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
            child: TappableText(
              text: _allSelected ? AppLanguage.selectNone : AppLanguage.selectAll,
              fontWeight: FontWeight.bold,
              onTap: () {
                setState(() => _allSelected
                    ? _selectedIds = []
                    : _selectedIds = widget.isSesh 
                        ? widget.seshList.map((e) => "${e.chatId}").toList() 
                        : widget.programsList.map((e) => "${e.chatId}").toList());
              },
            ),
          ),
          Expanded(
              child: Padding(
            padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
            child: ListView.builder(
              itemCount: widget.isSesh ? widget.seshList.length : widget.programsList.length,
              itemBuilder: (context, index) {
                String? id = widget.isSesh ? widget.seshList[index].chatId : widget.programsList[index].chatId;
                bool selected = _selectedIds.contains(id);
                return TappableContainer(
                  padding: EdgeInsets.all(Dimensions.LARGE_MARGIN),
                  onTap: () => selected ? _selectedIds.remove(id) : _selectedIds.add(id!),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.mainAccent : AppColors.transparent,
                    border: Border.symmetric(
                      horizontal: BorderSide(
                        color: selected ? AppColors.mainAccent : AppColors.thickWhiteBorder,
                        width: AppConstants.thickWhiteBorderWidth / 2,
                      ),
                      vertical: BorderSide(
                        color: selected ? AppColors.mainAccent : AppColors.thickWhiteBorder,
                        width: AppConstants.thickWhiteBorderWidth,
                      ),
                    ),
                    // borderRadius: BorderRadiusExtension.thickBorderRadius
                  ),
                  child: TextDisplay(
                    text: widget.isSesh ? widget.seshList[index].title : widget.programsList[index].title,
                    fontColor: selected ? FontColor.white : FontColor.deepBlue,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          )),
          Row(
            children: [
              Expanded(
                child: BaseButton(
                    text: AppLanguage.bcast,
                    onTap: () {
                      if (widget.isSesh) {
                        database.bcastMessageToSeshes(seshIds: _selectedIds, messageText: _message);
                      } else {
                        database.bcastMessageToPrograms(programIds: _selectedIds, messageText: _message);
                      }
                      Navigator.pop(context);
                      AppMethods.showToast(context, message: AppLanguage.messageBcasted);
                    }),
              ),
              Space(),
              Expanded(
                child: CancelButton(
                  onTap: () => Navigator.pop(context),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  bool get _allSelected => widget.isSesh 
      ?  widget.seshList.map((e) => e.chatId).toList().every((e) => _selectedIds.contains(e))
      :  widget.programsList.map((e) => e.chatId).toList().every((e) => _selectedIds.contains(e));
}
