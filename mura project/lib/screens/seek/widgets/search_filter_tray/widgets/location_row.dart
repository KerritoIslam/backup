
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/widgets/location_chooser.dart';
import 'package:mura/widgets/text_display.dart';

class LocationRow extends StatelessWidget {
  const LocationRow({
    super.key,
    required this.iconSize,
    required this.onLocationSelected,
    required this.address,
    required this.currLocation,
    this.smallHints = false,
  });

  final double iconSize;
  final Function(Position) onLocationSelected;
  final String? address;
  final Position? currLocation; 
  final bool smallHints;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(Icons.location_pin, size: iconSize, color: AppColors.red),
            ],
          ),
        ),
        Flexible(
          flex: 2,
          child: LocationChooser(
            progressIndicatorSize: 15,
            onSelected: (Map<String, dynamic> list) => onLocationSelected(list[AppConstants.location]),
            address: address,
            position: currLocation,
            color: FontColor.darkest,
            smallHints: smallHints,
            fontSize: FontSize.large,
            prefillCurrentLocation: true,
          )
        ),
      ]
    );
  }
}