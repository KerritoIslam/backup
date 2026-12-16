import 'package:flutter/material.dart';
import 'package:mura/screens/address_finder/widget/location_input.dart';
import 'address_finder.dart';

class MainAddressFinder extends StatefulWidget {
  const MainAddressFinder({
    super.key,
    required this.isSesh,
    this.seshProgram,
    this.defaultPlace,
    this.clearLocation,
    this.isBasicInfo = false,
    required this.onChanged,
    required this.onSubmit,
  });
  final bool isSesh;
  final bool isBasicInfo;
  final Function()? clearLocation;
  final Place? defaultPlace;
  final dynamic seshProgram;
  final Function(String value) onSubmit;
  final Function(dynamic seshProgram) onChanged;
  @override
  State<MainAddressFinder> createState() => _MainAddressFinderState();
}

class _MainAddressFinderState extends State<MainAddressFinder> {
  @override
  Widget build(BuildContext context) {
    return AddressFinder(
      defaultPlace: widget.defaultPlace,
      clearLocation: widget.clearLocation,
      isBasicInfo : widget.isBasicInfo,
      onSubmit: widget.onSubmit,
      onChanged: widget.onChanged,
      seshProgram: widget.seshProgram,
      isSesh: widget.isSesh,
    );
  }
}
