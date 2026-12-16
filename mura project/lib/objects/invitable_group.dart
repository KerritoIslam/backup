import 'package:mura/controllers/firebase/database.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/user_info.dart';

import 'sesh_program.dart';

class InviteGroup {
  String groupId;
  String title;
  List<String> members;
  bool? _allInvited;

  InviteGroup({required this.groupId, required this.title, required this.members});

  factory InviteGroup.fromMap(Map<String, dynamic> json) {
    return InviteGroup(
        groupId: json[AppConstants.groupId],
        title: json[AppConstants.title],
        members: List<String>.from(json[AppConstants.members]));
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.groupId: groupId,
      AppConstants.title: title,
      AppConstants.members: members
    };
  }

  Future<bool> allMembersInvited({required seshProgramId, required List<String>? chatMembers}) async {
    if (_allInvited != null) return _allInvited!;
    return await checkAllMembersAreInvited(seshProgramId: seshProgramId, chatMembers: chatMembers);
  }

  Future<bool> checkAllMembersAreInvited(
      {required String seshProgramId, required List<String>? chatMembers}) async {
    final database = Database();
    for (String member in members) {
      if (chatMembers?.where((id) => id == member).isNotEmpty ?? false) continue;
      final userSnapshot = await database.downloadUserInfo(userId: member);
      final UserInfo userInfo = UserInfo.fromSnapshot(userSnapshot);
      if (!userInfo.isInvitedTo(seshProgramId,isSeshInvite: false)) {
        return _allInvited = false;
      }
    }
    return _allInvited = true;
  }

  Future<void> inviteAllMembers(
      {required dynamic seshProgram,
      required UserInfo currentUserInfo,
      required List<String> chatMembers,
      required String email,
      required String notes}) async {
    for (String memberId in members) {
      // Check if Expelled
      if (seshProgram.expelled.contains(memberId)) {
        continue;
      }
      // Check if not a believer
      if (currentUserInfo.believersList!
          .where((element) => element == memberId)
          .toList()
          .isEmpty) continue;
      // Check if already inside sesh/program
      if (chatMembers.where((id) => id == memberId).isNotEmpty) continue;

      final database = Database();

      // Check if already invited

      final userSnapshot = await database.downloadUserInfo(userId: memberId);
      final memberInfo = UserInfo.fromSnapshot(userSnapshot);
      if (memberInfo.isInvitedTo(seshProgram.id,isSeshInvite: false)) continue;

      if (seshProgram is Sesh) {
        await database.inviteUserToSesh(value: Invite(seshProgramId: seshProgram.id!, senderId: currentUserInfo.userId, email: email, notes: notes).toMap(), userIdToInvite: memberId);
      } else {
        await database.inviteUserToProgram(value: Invite(seshProgramId: seshProgram.id!, senderId: currentUserInfo.userId, email: email, notes: notes).toMap(), userIdToInvite: memberId);
      }
    }
  }
}

class InviteGroups {
  List<InviteGroup> _groups = [];
  String _filterQuery = '';

  List<InviteGroup> get groups => [
        ..._groups
            .where((element) => element.title.toLowerCase().contains(_filterQuery.toLowerCase()))
      ];

  void setFilterQuery(String query) {
    _filterQuery = query;
  }

  void addGroup(InviteGroup group) {
    _groups.add(group);
  }

  void removeGroup(InviteGroup group) {
    _groups.remove(group);
  }

  void removeGroupsById(String groupId) {
    _groups.removeWhere((element) => element.groupId == groupId);
  }

  void setGroups({required List<InviteGroup> groups}) {
    _groups = groups;
  }

  void refreshInvitedInfo(String seshProgramId, List<String> chatMembers) async {
    for (var group in _groups) {
      await group.checkAllMembersAreInvited(seshProgramId: seshProgramId, chatMembers: chatMembers);
    }
  }
}