import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mura/miscellaneous/AppMethods.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/sesh_program.dart';
import 'package:mura/screens/address_finder/pages/main_address_finder.dart';
import 'package:mura/screens/seek/functions/update_link_text.dart';
import 'package:mura/widgets/dialogs/app_dialog.dart';
import 'package:uuid/uuid.dart';
import 'package:geolocator/geolocator.dart';

class LocationAutocomplete extends StatefulWidget {
  final String hintText;
  final bool virtual;
  final Function(Map<String, dynamic>) onSelect;
  final String? initialValue;
  final dynamic seshProgram;
  final String originalLink;
  final Function(String value) setOriginalLink;
  final TextEditingController textEditingController ;
  final Function(dynamic seshProgram) onChangedSeshProgram;
  const LocationAutocomplete({
    super.key, 
    required this.hintText, 
    required this.onSelect,
    this.virtual = false,
    this.initialValue, 
    this.seshProgram, 
    required this.textEditingController, 
    required this.originalLink, 
    required this.setOriginalLink, 
    required this.onChangedSeshProgram, 
  });

  @override
  State<LocationAutocomplete> createState() => LocationAutocompleteState();
}

class LocationAutocompleteState extends State<LocationAutocomplete> with WidgetsBindingObserver {
  String? _searchingWithQuery;
  late Iterable<Place> _lastOptions = <Place>[];

  final double _optionHeight = 40;
  final double iconSize = 30;
  FocusNode virtualFocusNode = FocusNode();
  bool didAddInitValue = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    virtualFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (virtualFocusNode.hasFocus) {
      widget.textEditingController.text = widget.originalLink;
    }else{
      updateLink(widget.seshProgram,widget.textEditingController,widget.onChangedSeshProgram,context);
    }
    setState(() {});
  }

  @override
  void dispose() {
    virtualFocusNode.removeListener(_onFocusChange);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.virtual ? Row(
            children: [
              Icon(Icons.location_pin,
                  size: iconSize,
                  color: virtualFocusNode.hasFocus
                      ? AppColors.mainAccent
                      : AppColors.feintDark),
              Expanded(
                child: TextField(
                  onChanged: (value){
                    widget.setOriginalLink(value);
                    widget.seshProgram.virtualLink = value;
                    widget.onChangedSeshProgram(widget.seshProgram);
                  },
                  focusNode: virtualFocusNode,
                  controller: widget.textEditingController,
                  decoration: InputDecoration( 
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: Dimensions.THIN_MARGIN),
                      border: InputBorder.none,
                      hintText: AppLanguage.pasteLinkIfApplicable,
                      hintStyle: TextStyle(color: AppColors.white)),
                ),
              ),
              if(widget.originalLink != widget.textEditingController.text)
                IconButton(
                  icon: Icon(
                    Icons.copy,
                    color: AppColors.feintDark,
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: widget.textEditingController.text));
                    AppMethods.showToast(context, message: AppLanguage.customVirtualLinkCopied);
                  },
                )
            ],
          ): 
    LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<Place>(
        fieldViewBuilder: (BuildContext context, TextEditingController textEditingController,
            FocusNode focusNode, VoidCallback onFieldSubmitted) {
          focusNode.addListener(()=>setState(() {}));
          if(!didAddInitValue) {
            textEditingController.text = widget.initialValue ?? "";
            didAddInitValue = true;
          }
          return Row(
            children: [
              Icon(Icons.location_pin, size: iconSize, color: focusNode.hasFocus || textEditingController.text.isNotEmpty ? AppColors.red : AppColors.feintDark),
              Expanded(
                child: TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: Dimensions.THIN_MARGIN),
                      border: InputBorder.none,
                      hintText: widget.hintText,
                      hintStyle: TextStyle(color: AppColors.white)),
                ),
              ),
              GestureDetector(
                onTap: (){
                  AppDialog.baseDialog(context,contentBox: MainAddressFinder(
                          isSesh: widget.seshProgram is Sesh,
                          onChanged: widget.onChangedSeshProgram,
                          seshProgram: widget.seshProgram,
                          onSubmit: (value) {
                            textEditingController.text = value; // Update the text field
                          },
                        ));
                },
                child: 
                  Icon(
                      Icons.share_location_rounded, 
                      size: iconSize, 
                      color: AppColors.feintDark
                      )
                ),
            ],
          );
        },
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: Alignment.topLeft,
          child: Material(
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(Dimensions.CARD_ROUNDING)),
            ),
            child: SizedBox(
              height: _optionHeight * options.length,
              width: constraints.biggest.width,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: options.length,
                shrinkWrap: false,
                itemBuilder: (BuildContext context, int index) {
                  final String option = options.elementAt(index).description;
                  return InkWell(
                    onTap: () {
                      onSelected(_lastOptions.elementAt(index));
                      _PlaceApi._onSelectPlace(_lastOptions.elementAt(index), widget.onSelect);
                      FocusScope.of(context).unfocus();
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.LARGE_MARGIN, vertical: Dimensions.NORMAL_MARGIN),
                      child: Text(option),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        optionsBuilder: (TextEditingValue textEditingValue) async {
          _searchingWithQuery = textEditingValue.text;
          final Iterable<Place> options = await _PlaceApi.search(_searchingWithQuery!);

          if (_searchingWithQuery != textEditingValue.text) {
            return _lastOptions;
          }

          _lastOptions = options;
          return options;
        },
        displayStringForOption: _displayStringForOption,
      ),
    );
  }

  String _displayStringForOption(Place place) {
    return place.description;
  }
}

class Place {
  String description;
  String placeId;
  Place({required this.description, required this.placeId});

  Map<String, dynamic> toMap() =>
      {AppConstants.description: description, AppConstants.placeId: placeId};
}

class _PlaceApi {
  static const String _googleMapsApiKey = AppConstants.googleAPIKey;
  static final String _sessionToken = const Uuid().toString();

  static Future<Iterable<Place>> search(String input) async {
    if (input == '') {
      return const Iterable<Place>.empty();
    }
    final responseBody =
        await _callGoogleMapsApi(AppConstants.autocomplete, "${AppConstants.input}=$input");
    final placesList = json.decode(responseBody)[AppConstants.predictions];

    return [
      ...placesList
          .map((place) => Place(
              description: place[AppConstants.description], placeId: place[AppConstants.placeId]))
          .toList()
    ];
  }

  static Future<String> _callGoogleMapsApi(String baseUrl, String requestUrl) async {
    String baseURL = _googleMapBaseUrl(baseUrl);
    String request = _googleMapRequestUrl(baseURL, requestUrl);
    var response = await http.get(Uri.parse(request));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception("Google Maps API call failed");
    }
  }

  static void _onSelectPlace(Place place, Function(Map<String, dynamic>) onSelect) async {
    Position? pos;
    String city = "";
    String stateRegion = "";
    await _callGoogleMapsApi(AppConstants.details, "${AppConstants.placeId}=${place.placeId}")
        .then((responseBody) {
      double lat = json.decode(responseBody)[AppConstants.result][AppConstants.geometry]
          [AppConstants.location][AppConstants.lat];
      double lng = json.decode(responseBody)[AppConstants.result][AppConstants.geometry]
          [AppConstants.location][AppConstants.lng];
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
          headingAccuracy: 0
        );
      List addressComponents =
          (json.decode(responseBody)[AppConstants.result][AppConstants.addressComponents] as List);
      city = getAddressComponent(addressComponents, AppConstants.locality);
      String state = getAddressComponent(addressComponents, AppConstants.administrativeAreaLevel);
      String country = getAddressComponent(addressComponents, AppConstants.country);
      if (country.toLowerCase() == AppConstants.unitedStates) {
        stateRegion = state;
      } else {
        stateRegion = country;
      }
    });
    onSelect({
      AppConstants.address: place.description,
      AppConstants.location: pos,
      AppConstants.basedInCity: city,
      AppConstants.basedInStateRegion: stateRegion
    });
  }

  static String getAddressComponent(List addressComponents, String component) {
    var comp = addressComponents.firstWhere(
        (element) => (element[AppConstants.types] as List).contains(component),
        orElse: () => null);
    return comp != null ? comp[AppConstants.longName] : AppLanguage.na;
  }

  static String _googleMapBaseUrl(String callType) =>
      "${AppConstants.googleMapsPlaceURL}/$callType/${AppConstants.json}";
  static String _googleMapRequestUrl(String baseURL, String input) =>
      "$baseURL?$input&${AppConstants.key}=$_googleMapsApiKey&${AppConstants.sessiontoken}=$_sessionToken";
}
