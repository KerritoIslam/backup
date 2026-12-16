import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/models/user_model.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/program/widgets/main_view_content/functions/program_disabled.dart';
import 'package:mura/widgets/sesh/widgets/expanded_view_content/functions/join_button_validation.dart';
import 'package:mura/widgets/sesh_dialog_content/sesh_dialog_content.dart';
import 'package:mura/widgets/toggle_button.dart';

void applySorts({
  required List<dynamic> listToDisplay, 
  required bool isSesh,
  required ToggleButtonList seshModeFilters, 
  required ToggleButtonList programModeFilters,
  required UserInfo userInfo,
  required UserModel userModel,
  required bool userAlreadyHaveMaxGoals,
}) {
    if (isSesh) {
      if (seshModeFilters.getValue(AppConstants.seshModeNearest)) _sortSeshByNearest(listToDisplay);
      if (seshModeFilters.getValue(AppConstants.seshModeSoonest)) _sortBySoonest(listToDisplay);
      if (seshModeFilters.getValue(AppConstants.seshModeShortest)) _sortByShortest(listToDisplay);
      if (seshModeFilters.getValue(AppConstants.seshModeFolks)) _sortByMostFolks(listToDisplay);
      if (seshModeFilters.getValue(AppConstants.seshModeEvent)) _filterByEvent(listToDisplay);
      if (seshModeFilters.getValue(AppConstants.seshModeFundraiser)) _filterByFundraiser(listToDisplay);
    } else {
      if (programModeFilters.getValue(AppConstants.programModePersonal)) _filterByPersonal(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeGroup)) _filterByGroup(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeInPerson)) _filterByInPerson(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeVirtual)) _filterByVirtual(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeInGym)) _filterByInGym(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeInPool)) _filterByInPool(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeInStudio)) _filterByInStudio(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeIsOutdoors)) _filterByOutdoors(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeIsOnField)) _filterByOnField(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeIsIndoors)) _filterByIndoors(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeHomeVisit)) _filterByHomeVisit(listToDisplay);
      if (programModeFilters.getValue(AppConstants.programModeOnCourt)) _filterByOnCourt(listToDisplay);
    }

    // push s/p with grey join button to the bottom

    listToDisplay.sort((a,b){
      if (a is Sesh && b is Sesh) {
      if (userNotAllowed(a, userModel, userInfo) && !userNotAllowed(b, userModel, userInfo)) {
        return 1;
      } else if (!userNotAllowed(a, userModel, userInfo) && userNotAllowed(b, userModel, userInfo)) {
        return -1;
      } else {
        return 0;
      }
      
    } else if (a is Program && b is Program) {
      if (programDisabled(
            a,
            userModel,
            userInfo,
            userInfo.checklist,
            setErrorMessage: (_) {},
            userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals,
          ) &&
          !programDisabled(b, userModel, userInfo, userInfo.checklist, setErrorMessage: (_) {}, userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals)) {
        return 1;
      } else {
        if (!programDisabled(a, userModel, userInfo, userInfo.checklist,
              setErrorMessage: (_) {}, userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals) &&
          programDisabled(b, userModel, userInfo, userInfo.checklist, setErrorMessage: (_) {}, userAlreadyHaveMaxGoals: userAlreadyHaveMaxGoals)) {
          return -1;
        } else {
          return 0;
        }
      }
    } else {
      return 0;
    }
    });
  }

  void _sortSeshByNearest(List<dynamic> list) => list.sort((a, b) => a.distance!.compareTo(b.distance as num));

  void _sortBySoonest(List<dynamic> list) => list.sort((a, b) => a.startTime.compareTo(b.startTime));

  void _sortByShortest(List<dynamic> list) => list.sort((a, b) => a.duration.compareTo(b.duration));

  void _sortByMostFolks(List<dynamic> list) => list.sort((a, b) => b.participantIds.length.compareTo(a.participantIds.length));
  
  void _filterByEvent(List<dynamic> list) => list.retainWhere((element) => element.seshType == SeshType.event.name);

  void _filterByFundraiser(List<dynamic> list) => list.retainWhere((element) => element.seshType == SeshType.fundraiser.name);

  void _filterByPersonal(List<dynamic> list) => list.retainWhere((element) => !element.isGroup);

  void _filterByGroup(List<dynamic> list) => list.retainWhere((element) => element.isGroup);
  
  void _filterByInPerson(List<dynamic> list) => list.retainWhere((element) => element.inPerson);

  void _filterByVirtual(List<dynamic> list) => list.retainWhere((element) => element.isVirtual);

  void _filterByInGym(List<dynamic> list) => list.retainWhere((element) => element.inGym);

  void _filterByInPool(List<dynamic> list) => list.retainWhere((element) => element.inPool);

  void _filterByInStudio(List<dynamic> list) => list.retainWhere((element) => element.inStudio);

  void _filterByOutdoors(List<dynamic> list) => list.retainWhere((element) => element.isOutdoors);

  void _filterByOnField(List<dynamic> list) => list.retainWhere((element) => element.isOnField);

  void _filterByIndoors(List<dynamic> list) => list.retainWhere((element) => element.isIndoors);

  void _filterByHomeVisit(List<dynamic> list) => list.retainWhere((element) => element.homeVisit);

  void _filterByOnCourt(List<dynamic> list) => list.retainWhere((element) => element.onCourt);

  void applyFilters({
    required List<dynamic> listToDisplay, 
    required bool isSesh, 
    required bool lowIntensitySelected, 
    required bool midIntensitySelected, 
    required bool highIntensitySelected, 
    required bool menSelected, 
    required bool womenSelected, 
    required RangeValues rangeValues, 
    required TextEditingController searchController
  }) {
      _filterByIntensity(listToDisplay, lowIntensitySelected, midIntensitySelected, highIntensitySelected);
      _filterBySex(listToDisplay, menSelected, womenSelected);
      _filterByAges(listToDisplay, rangeValues);
      _textFilter(listToDisplay, isSesh, searchController);
  }

  void _filterByIntensity(List<dynamic> list, bool lowIntensitySelected, bool midIntensitySelected, bool highIntensitySelected) {
    if (lowIntensitySelected || midIntensitySelected || highIntensitySelected) {
      list.retainWhere((element) => 
        (lowIntensitySelected && element.lowIntensity) 
        || (midIntensitySelected && element.midIntensity )
        || (highIntensitySelected && element.highIntensity));
    } 
  }

  void _filterBySex(List<dynamic> list, bool menSelected, bool womenSelected) {
    if (menSelected || womenSelected) {
      list.retainWhere((element) => (menSelected && element.forMen) || (womenSelected && element.forWomen));
    } 
  }

  void _filterByAges(List<dynamic> list, RangeValues rangeValues) => 
    list.removeWhere((element) => element.minAge > rangeValues.end || element.maxAge < rangeValues.start);

  void _textFilter(List list, bool isSesh, TextEditingController c) {
    final q = c.text.trim().toLowerCase();
    if (q.isEmpty) return;

    if (isSesh) {
      final filtered = list
          .whereType<Sesh>()
          .where((s) {
            final inTitle = (s.title).toLowerCase().contains(q);
            final inTags  = (s.tags).any((t) => t.toLowerCase().contains(q));
            return inTitle || inTags;
          })
          .toList();
      list..clear()..addAll(filtered);
    } else {
      final filtered = list
          .whereType<Program>()
          .where((p) => _shouldProgramBeRetainedInResults(q, p))
          .toList();
      list..clear()..addAll(filtered);
    }
  }

  bool _shouldProgramBeRetainedInResults(String searchTextLower, Program program) {
    if (searchTextLower.length >= AppConstants.minTextSearchLength) {
      bool nameWithMidContainsSearch = false;
      bool nameWithoutMidContainsSearch = false;
      if (program.authorUserInfo != null) {
        nameWithMidContainsSearch = _textSearch(
          program.authorUserInfo!.generateFullName(andTitle: true, andMiddleInitial: true),
          searchTextLower
        );
        nameWithoutMidContainsSearch = _textSearch(
          program.authorUserInfo!.generateFullName(andTitle: true, andMiddleInitial: false),
          searchTextLower
        );
      }
      bool focusContainsSearch = _textSearch(program.focus.join(), searchTextLower);
      bool plusesContainsSearch = _textSearch(program.pluses.join(), searchTextLower);
      bool credsContainsSearch = false;
      bool degreesContainsSearch = false;
      if (program.authorCredentials != null) {
        credsContainsSearch = _textSearch(
          program.authorCredentials?.certifications?.join(), 
          searchTextLower
        );
        degreesContainsSearch = _textSearch(
          program.authorCredentials?.degrees?.join(), 
          searchTextLower
        );
      }
      bool titleContainsSearch = _textSearch(program.title, searchTextLower);
      bool descriptionSearch = _textSearch(program.description, searchTextLower);
      return nameWithMidContainsSearch || nameWithoutMidContainsSearch || titleContainsSearch
        || credsContainsSearch || degreesContainsSearch || focusContainsSearch 
        || plusesContainsSearch || descriptionSearch;
    } else {
      return true;
    }
  }

  bool _textSearch(String? value, String searchTextLower) => 
    value != null 
      ? value.toLowerCase().contains(searchTextLower)
      : false;