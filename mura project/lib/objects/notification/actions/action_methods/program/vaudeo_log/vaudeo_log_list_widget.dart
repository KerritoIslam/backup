import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/models/call_log.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/notification/actions/action_methods/program/vaudeo_log/vadeo_log_listtile.dart';
import 'package:mura/widgets/text_display.dart';

class VaudeoLogListView extends StatefulWidget {
  const VaudeoLogListView({
    super.key,
    required this.isCaller,
  });
  final bool isCaller;

  @override
  State<VaudeoLogListView> createState() => _VaudeoLogListViewState();
}

class _VaudeoLogListViewState extends State<VaudeoLogListView> {
  List<CallLog> callLogs = [];
  bool loading = true;

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.89,
        child: Builder(builder: (context) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: AppColors.transparent,
            body: Column(
              children: [
                Expanded(
                  child: FutureBuilder(
                      future: _getLogsList(),
                      builder: (context, snapshot) {
                        return loading
                            ? Center(child: CircularProgressIndicator())
                            : _callLogsList;
                      }),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Future<void> _getLogsList() async {
    final userModel = UserModel.of(context);
    final database = Database(userId: userModel.userId);
    callLogs = await database.getCallLogs(userModel.userId, widget.isCaller);
    if (widget.isCaller) {
      callLogs = callLogs
          .where((call) =>
              call.status == CallStatus.dialled ||
              call.status == CallStatus.accepted)
          .toList();
    } else {
      callLogs = callLogs
          .where((call) =>
              call.status == CallStatus.missed ||
              call.status == CallStatus.dialled ||
              call.status == CallStatus.declined ||
              call.isEmergency)
          .toList();
    }
    setState(() {
      loading = false;
    });
  }

  Widget get _callLogsList {
    if (callLogs.isEmpty) {
      return Center(
        child: TextDisplay(
          text: AppLanguage.noCallLogs,
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
      physics: BouncingScrollPhysics(),
      itemCount: callLogs.length + 1,
      itemBuilder: (context, i) {
        if (i == callLogs.length) {
          return Padding(
            padding: EdgeInsets.only(top: Dimensions.NORMAL_MARGIN),
            child: TextDisplay(
              text: AppLanguage.logsInfoMessage,
              textAlign: TextAlign.center,
            ),
          );
        }
        return VaudeoListTile(
          otherUserId:
              widget.isCaller ? callLogs[i].receiverId : callLogs[i].callerId,
          isCaller: widget.isCaller,
          callLog: callLogs[i],
        );
      },
    );
  }
}
