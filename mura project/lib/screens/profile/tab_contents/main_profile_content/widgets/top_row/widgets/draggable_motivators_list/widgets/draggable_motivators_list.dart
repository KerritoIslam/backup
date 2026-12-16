import 'package:flutter/material.dart';
import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/believer_motivator.dart';
import 'user_drag_target.dart';

class DraggableMotivatorsList extends StatefulWidget {
  const DraggableMotivatorsList(
    {super.key,
    required this.isMotivators,
    required this.dragDisabled,
    required this.userList});

  final bool isMotivators;
  final bool dragDisabled;
  final List<BelieverMotivator> userList;

  @override
  State<DraggableMotivatorsList> createState() => _DraggableMotivatorsListState();
}

class _DraggableMotivatorsListState extends State<DraggableMotivatorsList> {
  List<BelieverMotivator> _chiefMotivators = [];
  List<BelieverMotivator> _supportingMotivators = [];
  late Database database;
  late UserModel userModel;

  @override
  void initState() {
    _setChiefsAndSupporting();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant DraggableMotivatorsList oldWidget) {
    if (oldWidget.userList.length != widget.userList.length) {
      _setChiefsAndSupporting();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    userModel = UserModel.of(context);
    database = Database(userId: userModel.userId);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isMotivators) 
          UserDragTargetRow(
            chiefsRow: true,
            userList: _chiefMotivators,
            onSwap: _onSwap, 
            dragDisabled: widget.dragDisabled,
            numChiefs: _chiefMotivators.length,
            numSupporting: _supportingMotivators.length),
        if (widget.isMotivators)
          UserDragTargetRow(
            chiefsRow: false,
            userList: _supportingMotivators, 
            onSwap: _onSwap, 
            dragDisabled: widget.dragDisabled,
            numChiefs: _chiefMotivators.length,
            numSupporting: _supportingMotivators.length)
        ]
    );
  }

  _onSwap(BelieverMotivator droppedUser, BelieverMotivator? droppedOnUser, bool doNothing) async {
    if (doNothing) return;
    if (droppedOnUser == null) {
      if (droppedUser.isChief != null) {
        if (!droppedUser.isChief!) {
          droppedUser.isChief = true;
          setState(() {
            _chiefMotivators.add(droppedUser);
            _supportingMotivators.removeWhere((e) => e.userId == droppedUser.userId);
          });
        } else {
          if (_chiefMotivators.length == 1) return;
          droppedUser.isChief = false;
          setState(() {
            _supportingMotivators.add(droppedUser);
            _chiefMotivators.removeWhere((e) => e.userId == droppedUser.userId);
          });
        }
        await database.updateUserMotivater(currentUserId: userModel.userId, motivateUserId: droppedUser.userId, motivatorValue: droppedUser.toMap());
      }
    } 
    // Do nothing if trying to swap chief with chief or supporting with supporting
    else if (droppedUser.isChief != null && droppedOnUser.isChief != null) {
      if (!(droppedUser.isChief! && droppedOnUser.isChief!) && !(!droppedUser.isChief! && !droppedOnUser.isChief!)) {
        int droppedIndex = droppedUser.isChief! ? _chiefMotivators.indexWhere((e) => e.userId == droppedUser.userId) : _supportingMotivators.indexWhere((e) => e.userId == droppedUser.userId);
        int droppedOnIndex = droppedOnUser.isChief! ? _chiefMotivators.indexWhere((e) => e.userId == droppedOnUser.userId) : _supportingMotivators.indexWhere((e) => e.userId == droppedOnUser.userId);
        droppedUser.isChief = !droppedUser.isChief!; 
        droppedOnUser.isChief = !droppedOnUser.isChief!;      
        setState(() {
          droppedUser.isChief!  ? _chiefMotivators[droppedOnIndex] = droppedUser : _supportingMotivators[droppedOnIndex] = droppedUser;
          droppedOnUser.isChief! ? _chiefMotivators[droppedIndex] = droppedOnUser : _supportingMotivators[droppedIndex] = droppedOnUser;
        });
        await Future.value(
          [
            database.updateUserMotivater(currentUserId: userModel.userId, motivateUserId: droppedUser.userId, motivatorValue: droppedUser.toMap()),
            database.updateUserMotivater(currentUserId: userModel.userId, motivateUserId: droppedOnUser.userId, motivatorValue: droppedOnUser.toMap())
          ]
        );
      }
    }    
  }

  _setChiefsAndSupporting() {
    // Sort chiefs first
    _chiefMotivators = widget.userList.where((e) => e.isChief ?? false)
      .toList()
      ..sort((a, b) => (a.titleAndNameString)
          .compareTo(b.titleAndNameString));

    // Sort supporting
    _supportingMotivators = widget.userList.where((e) => !(e.isChief ?? true))
      .toList()
      ..sort((a, b) => (a.titleAndNameString)
          .compareTo(b.titleAndNameString));
  }
}