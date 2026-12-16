import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:mura/widgets/buttons.dart';
import 'package:mura/widgets/space.dart';
import 'package:uuid/uuid.dart';
import 'package:mura/widgets/loading_indicator.dart';
import 'package:mura/widgets/tappables/tappable_text.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:geolocator/geolocator.dart';
import '../controllers/location_methods.dart';
import '../miscellaneous/constants/app_language.dart';

class LocationChooser extends StatefulWidget {
  const LocationChooser(
    {super.key, 
    required this.onSelected,
    this.position,
    this.address,
    this.color = FontColor.button,
    this.fontSize = FontSize.normal,
    this.fontWeight = FontWeight.bold,
    this.citiesOnly = false,
    this.addressOnly = false,
    this.hideCurrentLocationButton = false,
    this.onTap,
    this.tapDisabled = false,
    this.tapDisabledText,
    this.customSelectHint,
    this.wrapInTappableContainer = false,
    this.wrapContainerWidth,
    this.wrapContainerDecoration,
    this.textAlign,
    this.progressIndicatorSize,
    this.smallHints = false,
    this.prefillCurrentLocation = false,
  });
  final Function(Map<String, dynamic>) onSelected;
  final Position? position;
  final String? address;
  final FontColor color;
  final FontSize fontSize;
  final FontWeight fontWeight;
  final bool citiesOnly;
  final bool addressOnly;
  final bool hideCurrentLocationButton;
  final Function()? onTap;
  final bool tapDisabled;
  final String? tapDisabledText;
  final String? customSelectHint;
  final bool wrapInTappableContainer;
  final double? wrapContainerWidth;
  final BoxDecoration? wrapContainerDecoration;
  final TextAlign? textAlign;
  final double? progressIndicatorSize;
  final bool smallHints;
  final bool prefillCurrentLocation;

  @override
  State<LocationChooser> createState() => _LocationChooserState();
}

class _LocationChooserState extends State<LocationChooser> {
  Position? currentLocation;
  Position? selectedPosition;
  String? selectedAddress;
  bool isLoading = false;

  @override
  initState() {
    LocationMethods.currentPosition(context).then((value) {
      if(mounted) {
        setState(() {
        currentLocation = value;
        if(widget.prefillCurrentLocation) selectedPosition = value;
      });
      }
    });
    selectedPosition = widget.position;
    selectedAddress = widget.address;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return isLoading ? SizedBox(
      height: widget.progressIndicatorSize,
      width: widget.progressIndicatorSize,
      child: LoadingIndicator()
    ): 
    widget.wrapInTappableContainer 
      ? GestureDetector(
        onTap: widget.tapDisabled ? null : onTap,
        child: Container(
          padding: EdgeInsets.all(Dimensions.NORMAL_MARGIN),
          width: widget.wrapContainerWidth,
          decoration: widget.wrapContainerDecoration,
          child: TextDisplay(
            text: _displayText,
            fontColor: widget.color,
            textAlign: widget.textAlign ?? TextAlign.center,
            fontSize: widget.fontSize,
            fontWeight: widget.fontWeight,
          )
        )
      )
      : TappableText(
        onTap: widget.tapDisabled ? null : onTap,
        text: _displayText,
        fontColor: widget.color,
        textAlign: widget.textAlign ?? TextAlign.center,
        fontSize: widget.fontSize,
        fontWeight: widget.fontWeight,
      );
  }

  void onTap() {
    AppDialog.glassDialog(
      context,
      content: LocationFinderDialogContent(
        onSelect: (Map<String, dynamic> addressAndLocation) {
          setState(() {
            selectedAddress = addressAndLocation[AppConstants.address];
            selectedPosition = addressAndLocation[AppConstants.location];
          });
          widget.onSelected(addressAndLocation);
        },
        startLoading: () => setState(() {isLoading = true;}),
        endLoading: () => setState(() {isLoading = false;}),
        citiesOnly: widget.citiesOnly,
        hideCurrentLocationButton: widget.hideCurrentLocationButton,
      )
    );
    if (widget.onTap != null) widget.onTap!();
  }

  String get _displayText {
    if (widget.tapDisabled && widget.tapDisabledText != null 
      && widget.tapDisabledText!.isNotBlank) {
      return widget.tapDisabledText!;
    } else if (selectedAddress != null) {
      return selectedAddress!;
    } else if (selectedPosition == null) {
      return widget.customSelectHint ?? (widget.smallHints ? AppLanguage.select : AppLanguage.selectLocation);
    } else if (_isSelectedSameAsCurrentLocation) {
      return widget.smallHints ? AppLanguage.current : AppLanguage.currentLocation;
    } else {
      return "${selectedPosition!.latitude},${selectedPosition!.longitude}";
    }
  }

  bool get _isSelectedSameAsCurrentLocation {
    if(selectedPosition != null && currentLocation != null) {
      return Geolocator.distanceBetween(selectedPosition!.latitude, selectedPosition!.longitude, currentLocation!.latitude, currentLocation!.longitude) <= 2;
    } else {
      return false;
    }
  }
}

class LocationFinderDialogContent extends StatefulWidget {
  const LocationFinderDialogContent({
    super.key,
    required this.onSelect,
    required this.startLoading,
    required this.endLoading,
    this.citiesOnly = false,
    this.addressOnly = false,
    this.hideCurrentLocationButton = false
  });

  final Function(Map<String, dynamic>) onSelect;
  final Function() startLoading;
  final Function() endLoading;
  final bool citiesOnly;
  final bool addressOnly;
  final bool hideCurrentLocationButton;

  @override
  State<LocationFinderDialogContent> createState() => _LocationFinderDialogContentState();
}

class _LocationFinderDialogContentState extends State<LocationFinderDialogContent> {
  final TextEditingController _controller = TextEditingController();
  final Uuid _uuid = const Uuid();
  String _sessionToken = const Uuid().toString();
  List<dynamic>_placeList = [];
  final String _googleMapsApiKey = AppConstants.googleAPIKey;
  final double _buttonHeight = 30;

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          Space(),
          if (!widget.hideCurrentLocationButton)
            BaseButton(
              text: AppLanguage.useCurrentLocation,
              onTap: () => _selectCurrentLocation(context),
              height: _buttonHeight,
            ),
          TextField(
            controller: _controller,
            autocorrect: false,
            decoration: const InputDecoration(
              hintText: AppLanguage.selectLocation,
              focusColor: Colors.white,
              prefixIcon: Icon(
                  Icons.map
              ),
            ),
            onChanged: (value) => _onChanged,
          ),
          Expanded(
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: _placeList.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_placeList[index][AppConstants.description]),
                    onTap: () => _selectAddress(index),
                  );
                },
              )
          )
        ]
    );
  }

  void _selectCurrentLocation(BuildContext context) async {
    widget.startLoading();
    Navigator.pop(context);
    final Position? picked = await LocationMethods.currentPosition(context);
    widget.onSelect({AppConstants.address: null, AppConstants.location: picked});
    widget.endLoading();
  }

  void get _onChanged {
    setState(() {
      _sessionToken = _uuid.v4();
    });
    getSuggestion(_controller.text);
  }

  void getSuggestion(String input) async {
    if (widget.citiesOnly) input = "$input&types=(cities)";
    if (widget.addressOnly) input = "$input&types=address";
    await _callGoogleMapsApi(AppConstants.autocomplete, "${AppConstants.input}=$input")
      .then((responseBody) {
        setState(() {
          _placeList = json.decode(responseBody)[AppConstants.predictions];
        });
      });
  }

  void _selectAddress(int index) async {
    widget.startLoading();
    Navigator.pop(context);
    Position? pos;
    String city = "";
    String stateRegion = "";
    await _callGoogleMapsApi(AppConstants.details, "${AppConstants.placeId}=${_placeList[index][AppConstants.placeId]}")
        .then((responseBody) {
      double lat = json.decode(responseBody)[AppConstants.result][AppConstants.geometry][AppConstants.location][AppConstants.lat];
      double lng = json.decode(responseBody)[AppConstants.result][AppConstants.geometry][AppConstants.location][AppConstants.lng];
      pos = Position(
          latitude: lat,
          longitude: lng,
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          timestamp: DateTime.now(),
          floor: 0, 
          altitudeAccuracy: 0, 
          headingAccuracy: 0,
        );
      List addressComponents = (json.decode(responseBody)[AppConstants.result][AppConstants.addressComponents] as List);
      city = getAddressComponent(addressComponents, AppConstants.locality);
      String state = getAddressComponent(addressComponents, AppConstants.administrativeAreaLevel);
      String country = getAddressComponent(addressComponents, AppConstants.country);
      if (country.toLowerCase() == AppConstants.unitedStates) {
        stateRegion = state;
      } else {
        stateRegion = country;
      }
    });
    widget.onSelect({
      AppConstants.address: _placeList[index][AppConstants.description],
      AppConstants.location: pos,
      AppConstants.basedInCity: city,
      AppConstants.basedInStateRegion: stateRegion
    });
    widget.endLoading();
  }

  String getAddressComponent(List addressComponents, String component) {
    var comp = addressComponents.firstWhere((element) => (element[AppConstants.types] as List).contains(component), orElse: () => null);
    return comp != null ? comp[AppConstants.longName] : AppLanguage.na;
  }

  Future<String> _callGoogleMapsApi(String baseUrl, String requestUrl) async {
    String baseURL = _googleMapBaseUrl(baseUrl);
    String request = _googleMapRequestUrl(baseURL, requestUrl);
    var response = await http.get(Uri.parse(request));
    if (response.statusCode == 200) {
      return response.body;}
    else {
      throw Exception("Google Maps API call failed");
    }
  }

  String _googleMapBaseUrl(String callType) => "${AppConstants.googleMapsPlaceURL}/$callType/${AppConstants.json}";
  String _googleMapRequestUrl(String baseURL, String input) => "$baseURL?$input&${AppConstants.key}=$_googleMapsApiKey&${AppConstants.sessiontoken}=$_sessionToken";
}