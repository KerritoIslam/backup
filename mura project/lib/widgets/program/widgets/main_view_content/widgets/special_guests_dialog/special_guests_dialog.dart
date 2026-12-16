import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/extensions/border.dart';
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/program/widgets/main_view_content/widgets/special_guests_dialog/widgets/special_guests_list.dart';
import 'package:mura/widgets/space.dart';
import 'package:mura/widgets/input_fields/search_box_input.dart';

class SpecialGuestsDialog extends StatefulWidget {
  const SpecialGuestsDialog({
    super.key,
    required this.program,
    required this.userInfo
  });

  final Program program;
  final UserInfo userInfo;

  @override
  State<SpecialGuestsDialog> createState() => _SpecialGuestsDialogState();
}

class _SpecialGuestsDialogState extends State<SpecialGuestsDialog> {
  final TextEditingController _controller = TextEditingController();
  late Database database;
  Set<String> believersbelievingList = {};
  bool _showLoadingIndicator = false;

  @override
  void initState() {
    List<String> believers = widget.userInfo.believersList ?? [];
    List<String> believing = widget.userInfo.believingList ?? [];
    believersbelievingList = (believers + believing).toSet();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);

    return Expanded(
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: AppColors.transparent,
            body: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Space(),
                      SearchBoxInput(
                        controller: _controller,
                        hint: AppLanguage.inviteSpecialGuest,
                        border: OutlineInputBorderExtension.thickWhiteOutlineBorder,
                        onChanged: (String text) {}
                      ),
                      Expanded(
                        flex: 6,
                        child: FutureBuilder(
                          future: _downloadUserInfos,
                          builder: (BuildContext context, AsyncSnapshot snapshot) {
                            if (!snapshot.hasData) {
                              return LoadingIndicator();
                            } else {
                              List<UserInfo> userInfos = [];
                              (snapshot.data as Map<String, dynamic>).forEach((key, value) {
                                UserInfo user = UserInfo.fromMap(value);
                                user.userId = key;
                                userInfos.add(user);
                              });
                              userInfos = _filterList(userInfos);
                              return SpecialGuestsList(
                                userInfos: userInfos,
                                program: widget.program,
                                onLoadChange: () => setState(() => _showLoadingIndicator = !_showLoadingIndicator),
                              );
                            }
                          },
                        )
                      ),
                    ]
                  ) 
                )
              ]
            )
          ),
          if (_showLoadingIndicator)
            LoadingIndicator()
        ]
      )
    );
  }

  Future get _downloadUserInfos => database.downloadListOfUserInfos(userIds: believersbelievingList.toList());

  List<UserInfo> _filterList(List<UserInfo> userInfos) {
    String searchValue = _controller.text.toLowerCase();
    if (searchValue.isBlank) {
      return userInfos;
    } else {
      return userInfos.where((e) =>
        e.firstNameLower.startsWith(searchValue) 
        || e.lastNameLower.startsWith(searchValue) 
        || e.fullName.toLowerCase().startsWith(searchValue)
      ).toList();
    }
  }
}