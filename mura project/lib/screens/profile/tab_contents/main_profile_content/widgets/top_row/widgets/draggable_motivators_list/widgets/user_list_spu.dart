import 'package:flutter/material.dart';
import 'package:mura/controllers/navigation.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/widgets/database_widget.dart';
import 'package:mura/widgets/user_list/widgets/user_card.dart';

class UserListSPU extends StatelessWidget {
  const UserListSPU(
      {super.key,
      required this.usersList,
      required this.deleteModeOn,
      this.onDelete,
      this.controller});

  final List<BelieverMotivator?> usersList;
  final bool deleteModeOn;
  final ScrollController? controller;
  final Function(String)? onDelete;

  @override
  Widget build(BuildContext context) {
    Database database = Database();
    return ListView(
      controller: controller,
      children: createBatches(usersList)
          .map((userBatch) => Row(
                children: userBatch
                    .map((user) => user == null
                      ? UserCard(user: user)
                      : DatabaseWidget(
                        databaseCall:
                            database.getUserInfoStream(userId: user.userId),
                        pageGenerator: (rawdata) {
                          user.updateFromUserInfo(rawdata);
                          return UserCard(
                              user: user,
                              onTap: (tapUser) {
                                if (tapUser != null) {
                                  Navigator.pop(context);
                                  Navigation.openProfile(context,
                                      userId: user.userId, replaceCurrent: true);
                                }
                              },
                              deleteModeOn: deleteModeOn,
                              onDelete: onDelete);
                        },
                        downloadMethod: DownloadMethod.stream))
                    .toList(),
              ))
          .toList(),
    );
  }

  List<List<BelieverMotivator?>> createBatches(List<BelieverMotivator?> inputList,
      {int batchSize = 4}) {
    List<List<BelieverMotivator?>> batches = [];
    for (int i = 0; i < inputList.length; i += batchSize) {
      int end =
          (i + batchSize < inputList.length) ? i + batchSize : inputList.length;
      batches.add(inputList.sublist(i, end));
    }
    return batches;
  }
}
