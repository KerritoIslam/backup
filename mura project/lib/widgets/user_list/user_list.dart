import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/checkbox.dart';
import 'package:mura/widgets/space.dart' as sp;
import 'package:mura/widgets/user_list/widgets/user_card.dart';

class UserList extends StatefulWidget {
  const UserList({
    super.key,
    required this.userList,
    this.onDone,
  });

  final List<BelieverMotivator> userList;
  final Function(List<BelieverMotivator> selectedUsers)? onDone;

  @override
  State<UserList> createState() => _UserListState();
}

class _UserListState extends State<UserList> {
  List<BelieverMotivator> selected = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(
            height: MediaQuery.of(context).size.height * .23,
            child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.userList.length,
                itemBuilder: (context, index) {
                  BelieverMotivator user = widget.userList.elementAt(index);
                  bool isSelected =
                      selected.indexWhere((e) => e.userId == user.userId) != -1;
                  return Column(children: [
                    Expanded(
                        child: Padding(
                            padding: EdgeInsets.all(Dimensions.SLIM_MARGIN),
                            child: UserCard(user: user, onTap: _onTap))),
                    sp.Space(spacing: sp.Spacing.xsmall),
                    MuraCheckbox(
                        checked: isSelected,
                        onChanged: () => _onTap(user),
                        type: CheckboxType.circle)
                  ]);
                })),
        SubmitButton(onTap: () => widget.onDone?.call(selected))
      ],
    );
  }

  _onTap(BelieverMotivator? user) {
    if (user != null) {
      setState(() {
        if (selected.contains(user)) {
          selected.remove(user);
        } else if (selected.isEmpty) {
          selected.add(user);
        }
      });
    }
  }
}
