import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/widgets/loading_indicator.dart';

enum DownloadMethod { future, stream }

class DatabaseWidget extends StatelessWidget {
  const DatabaseWidget(
      {super.key,
      required this.databaseCall,
      required this.pageGenerator,
      required this.downloadMethod,
      this.isDownloadingCollection = false,
      this.assignId = false,
      this.isDownloadingListMap = false,
      this.isDownloadingMap = false,
      this.loadingIndicator,
      this.showLoading = true});

  final dynamic databaseCall;
  final Widget Function(Map<String, dynamic> rawData) pageGenerator;
  final DownloadMethod downloadMethod;
  final bool isDownloadingCollection;
  final bool assignId;
  final bool isDownloadingListMap;
  final bool isDownloadingMap;
  final Widget? loadingIndicator;
  final bool showLoading;

  @override
  Widget build(BuildContext context) {
    if (downloadMethod == DownloadMethod.future) {
      return FutureBuilder(future: databaseCall, builder: _contentGenerator);
    } else {
      return StreamBuilder(stream: databaseCall, builder: _contentGenerator);
    }
  }
  
  Widget _contentGenerator(BuildContext context, AsyncSnapshot snapshot) {
    if (!snapshot.hasData) {
      if (showLoading) return loadingIndicator ?? LoadingIndicator();
      return pageGenerator({});
    } else {
      if (isDownloadingCollection) {
        final documentList = (snapshot.data as QuerySnapshot?)?.docs;

        if (documentList == null) return Container();
        List<Map<String, dynamic>> documentMaps = [];
        for (var element in documentList) {
          final elementData = (element.data() ?? {}) as Map<String, dynamic>;
          elementData[AppConstants.id] = element.id;
          documentMaps.add(elementData);
        }

        Map<String, dynamic> rawMap = {AppConstants.content: documentMaps};
        return pageGenerator(rawMap);
      } else if (isDownloadingListMap) {
        return pageGenerator(snapshot.data as Map<String, Map<String, dynamic>>);
      } else if (isDownloadingMap) {
        final elementData = snapshot.data ?? [];
        Map<String, dynamic> rawMap = {AppConstants.content: elementData};
        return pageGenerator(rawMap);
      } else {
        var rawData = (snapshot.data as DocumentSnapshot).data();
        Map<String, dynamic> rawMap = {};
        if (rawData != null) rawMap = rawData as Map<String, dynamic>;
        if (assignId) rawMap[AppConstants.id] = (snapshot.data as DocumentSnapshot).id;
        return pageGenerator(rawMap);
      }
    }
  }
}
