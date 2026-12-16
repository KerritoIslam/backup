import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:mura/miscellaneous/constants/app_language.dart';
import 'package:mura/miscellaneous/constants/colors.dart';
import 'package:mura/miscellaneous/constants/dimensions.dart';
import 'package:mura/objects/user_info.dart';
import 'package:mura/widgets/text_display.dart';
import 'package:uuid/uuid.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire3/geoflutterfire3.dart';
import 'dart:async';

class LocationInput extends StatefulWidget {
  final Function(Map<String, dynamic>) onSelect;
  final bool isDark;
  final bool isBasicInfo;
  final Function(Place value) goToLocation;
  final Function(Place place) removeFromFavorites;
  final Function(String value) onSubmit;
  final UserInfo? userInfo;
  const LocationInput({
    super.key,
    required this.isDark,
    this.isBasicInfo = false,
    required this.onSelect,
    required this.onSubmit,
    required this.goToLocation,
    required this.removeFromFavorites,
    this.userInfo,
  });

  @override
  State<LocationInput> createState() => LocationInputState();
}

class LocationInputState extends State<LocationInput>
    with WidgetsBindingObserver {
  String? _searchingWithQuery;
  late Iterable<Place> _lastOptions = <Place>[];
  final double _optionHeight = 40;
  final double iconSize = 30;
  FocusNode focusNode = FocusNode();
  bool didAddInitValue = false;
  bool showFavourite = true;
  bool showAll = false;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<Place>(
        fieldViewBuilder: (BuildContext context,
            TextEditingController textEditingController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted) {
          focusNode.addListener(() => setState(() {}));
          return SizedBox(
            height: showFavourite ? null : 52,
            child: Column(
              children: [
                SearchTextField(
                    isDark: widget.isDark,
                    textEditingController: textEditingController,
                    focusNode: focusNode,
                    onChanged: (value) {
                      showFavourite = value.isEmpty;
                      showAll = false;
                      setState(() {});
                    }),
                if (!widget.isBasicInfo && showFavourite)
                  favouritLocationList(
                      widget.userInfo!.starredLocations ?? [],
                      widget.goToLocation,
                      widget.removeFromFavorites,
                      textEditingController),
              ],
            ),
          );
        },
        optionsViewBuilder: (context, onSelected, options) => showFavourite
            ? const SizedBox()
            : Align(
                alignment: Alignment.topLeft,
                child: Material(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(Dimensions.CARD_ROUNDING)),
                  ),
                  child: locationList(options, constraints, onSelected),
                ),
              ),
        optionsBuilder: (TextEditingValue textEditingValue) async {
          _searchingWithQuery = textEditingValue.text;
          final Iterable<Place> options =
              await PlaceApi.search(_searchingWithQuery!);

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

  SizedBox locationList(Iterable<Place> options, BoxConstraints constraints,
      AutocompleteOnSelected<Place> onSelected) {
    return SizedBox(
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
              PlaceApi._onSelectPlace(
                  _lastOptions.elementAt(index), widget.onSelect);
              widget.onSubmit(option);
              FocusScope.of(context).unfocus();
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.SLIM_MARGIN,
                  vertical: Dimensions.NORMAL_MARGIN),
              child: Expanded(child: Text(option)),
            ),
          );
        },
      ),
    );
  }

  Padding favouritLocationList(
      List<Place> options,
      Function(Place value) goToLocation,
      Function(Place place) removeFromFavourite,
      TextEditingController textEditingController) {
    double height = showAll
        ? _optionHeight * options.length
        : options.length > 2
            ? _optionHeight * 2
            : _optionHeight * options.length;
    List<Place> recentPlaces = options.reversed.toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0),
      child: Column(
        children: [
          Container(
            color: AppColors.white,
            height: height,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: showAll
                  ? recentPlaces.length
                  : recentPlaces.length > 2
                      ? 2
                      : recentPlaces.length,
              shrinkWrap: false,
              itemBuilder: (BuildContext context, int index) {
                bool isFavourite = recentPlaces
                    .any((e) => recentPlaces[index].placeId == e.placeId);
                final String option = recentPlaces.elementAt(index).description;
                return InkWell(
                  onTap: () {
                    goToLocation(recentPlaces[index]);
                    widget.onSubmit(option);
                    FocusScope.of(context).unfocus();
                    textEditingController.text = option;
                    setState(() {
                      showFavourite = false;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.SLIM_MARGIN,
                        vertical: Dimensions.NORMAL_MARGIN),
                    child: Row(
                      children: [
                        GestureDetector(
                            onTap: () {
                              removeFromFavourite(options[index]);
                            },
                            child: Icon(
                              isFavourite ? Icons.star : Icons.star_border,
                              color: AppColors.secondaryAccent,
                            )),
                        const SizedBox(
                          width: 5,
                        ),
                        Expanded(
                            child: Text(
                          option,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        )),
                        Icon(
                          Icons.search,
                          color: AppColors.mainDark,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (options.length > 2)
            Container(
              color: AppColors.white,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    showAll = !showAll;
                  });
                },
                child: Center(
                  child: Text(
                    !showAll ? AppLanguage.seeMore : AppLanguage.seeLess,
                    style: TextStyle(color: AppColors.mainDark),
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }

  String _displayStringForOption(Place place) {
    return place.description;
  }
}

class SearchTextField extends StatelessWidget {
  const SearchTextField(
      {super.key,
      required this.focusNode,
      required this.isDark,
      required this.onChanged,
      required this.textEditingController});
  final TextEditingController textEditingController;
  final FocusNode focusNode;
  final Function(String value) onChanged;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onChanged: onChanged,
      controller: textEditingController,
      focusNode: focusNode,
      textInputAction: TextInputAction.search,
      style: TextStyle(
          color: !isDark ? FontColor.deepBlue.color : FontColor.white.color,
          fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
          ),
          child: Text(
            String.fromCharCode(Icons.search.codePoint),
            style: TextStyle(
                color:
                    focusNode.hasFocus ? AppColors.mainAccent : AppColors.white,
                fontWeight: FontWeight.bold,
                fontSize: FontSize.huge.fontSize,
                fontFamily: Icons.search.fontFamily,
                package: Icons.search.fontPackage),
          ),
        ),
        prefixIconConstraints: BoxConstraints(),
        hintText: AppLanguage.addressFinder,
        contentPadding: EdgeInsets.symmetric(
          horizontal: Dimensions.NORMAL_MARGIN,
        ),
        hintStyle: TextStyle(
            color: AppColors.white,
            fontSize: FontSize.xlarge.fontSize,
            fontWeight: FontWeight.normal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.white,
            width: AppConstants.thickWhiteBorderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            width: AppConstants.thickWhiteBorderWidth,
            color: Colors.white,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            width: AppConstants.thickWhiteBorderWidth,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class Place {
  String description;
  String placeId;
  Position? location;
  String? country = '';
  String? state = '';
  String? city = '';
  String? alpha2Code = '';
  Place(
      {required this.description,
      required this.placeId,
      this.location,
      this.alpha2Code,
      this.country,
      this.state,
      this.city});

  Map<String, dynamic> toMap() {
    final geo = GeoFlutterFire();
    return {
      AppConstants.description: description,
      AppConstants.placeId: placeId,
      AppConstants.location: location != null
          ? geo
              .point(
                  latitude: location!.latitude, longitude: location!.longitude)
              .data
          : null,
      AppConstants.alpha2Code: alpha2Code,
      AppConstants.country: country,
      AppConstants.state: state,
      AppConstants.city: city,
    };
  }

  factory Place.fromMap(Map<String, dynamic> map) {
    final loc = map[AppConstants.location] ?? {};
    final GeoPoint? point = loc['geopoint'];
    return Place(
      location: point != null
          ? Position(
              longitude: point.longitude,
              latitude: point.latitude,
              accuracy: 0,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0,
              timestamp: DateTime.now(),
              altitudeAccuracy: 0,
              headingAccuracy: 0,
            )
          : null,
      description: map[AppConstants.description],
      placeId: map[AppConstants.placeId],
    );
  }
}

class PlaceApi {
  static const String _googleMapsApiKey = AppConstants.googleAPIKey;
  static final String _sessionToken = const Uuid().toString();
  static Future<Place?> getLocationInfo(double lat, double lng) async {
    final responseBody = await _callGoogleMapsLocationApi(
        AppConstants.googleMapsAddressLookUp, lat.toString(), lng.toString());
    final results = json.decode(responseBody)[AppConstants.results];
    String country = '';
    String state = '';
    String city = '';
    String alpha2Code ='';
    if (results.isNotEmpty) {
      final addressComponents = results[0][AppConstants.formattedAddress];
      final placeId = results[0][AppConstants.placeId];
      List addressComponent = results[0]
          [AppConstants.addressComponents] as List;
      city = getAddressComponent(addressComponent, AppConstants.locality);
      state = getAddressComponent(
          addressComponent, AppConstants.administrativeAreaLevel);
      country =
          getAddressComponent(addressComponent, AppConstants.country);
      alpha2Code =
          getAddressComponentShortName(addressComponent, AppConstants.country);

      return Place(
          city: city,
          alpha2Code:alpha2Code,
          country: country,
          state: state,
          description: addressComponents,
          placeId: placeId,
          location: Position(
              altitudeAccuracy: 0,
              headingAccuracy: 0,
              longitude: lng,
              latitude: lat,
              timestamp: DateTime.now(),
              accuracy: 0,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0));
    }
    return null;
  }

  static Future<Iterable<Place>> search(String input) async {
    if (input == '') {
      return const Iterable<Place>.empty();
    }
    final responseBody = await _callGoogleMapsApi(
        AppConstants.autocomplete, "${AppConstants.input}=$input");
    final placesList = json.decode(responseBody)[AppConstants.predictions];
    return [
      ...placesList
          .map((place) => Place(
              description: place[AppConstants.description],
              placeId: place[AppConstants.placeId]))
          .toList()
    ];
  }

  static Future<String> _callGoogleMapsApi(
      String baseUrl, String requestUrl) async {
    String baseURL = _googleMapBaseUrl(baseUrl);
    String request = _googleMapRequestUrl(baseURL, requestUrl);
    var response = await http.get(Uri.parse(request));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception("Google Maps API call failed");
    }
  }

  static Future<String> _callGoogleMapsLocationApi(
      String baseUrl, String lat, String lng) async {
    String request = _googleMapLocationRequestUrl(baseUrl, lat, lng);
    var response = await http.get(Uri.parse(request));
    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception("Google Maps API call failed");
    }
  }

  static void _onSelectPlace(
      Place place, Function(Map<String, dynamic>) onSelect) async {
    Position? pos;
    String city = "";
    String stateRegion = "";
    String country = "";
    String state = "";
    String alpha2Code ="";
    await _callGoogleMapsApi(
            AppConstants.details, "${AppConstants.placeId}=${place.placeId}")
        .then((responseBody) {
      double lat = json.decode(responseBody)[AppConstants.result]
          [AppConstants.geometry][AppConstants.location][AppConstants.lat];
      double lng = json.decode(responseBody)[AppConstants.result]
          [AppConstants.geometry][AppConstants.location][AppConstants.lng];
      pos = Position(
        latitude: lat,
        longitude: lng,
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        timestamp: DateTime.now(),
        altitudeAccuracy: 0,
        headingAccuracy: 0,
        floor: 0,
      );
      List addressComponents = (json.decode(responseBody)[AppConstants.result]
          [AppConstants.addressComponents] as List);
      city = getAddressComponent(addressComponents, AppConstants.locality);
      state = getAddressComponent(
          addressComponents, AppConstants.administrativeAreaLevel);
      country =
          getAddressComponent(addressComponents, AppConstants.country);
      alpha2Code =
          getAddressComponentShortName(addressComponents, AppConstants.country);
      if (country.toLowerCase() == AppConstants.unitedStates) {
        stateRegion = state;
      } else {
        stateRegion = country;
      }
    });
    onSelect({
      AppConstants.alpha2Code : alpha2Code,
      AppConstants.country : country,
      AppConstants.placeId: place.placeId,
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

  static String getAddressComponentShortName(List addressComponents, String component) {
    var comp = addressComponents.firstWhere(
        (element) => (element[AppConstants.types] as List).contains(component),
        orElse: () => null);
    return comp != null ? comp[AppConstants.shortName] : AppLanguage.na;
  }

  static String _googleMapBaseUrl(String callType) =>
      "${AppConstants.googleMapsPlaceURL}/$callType/${AppConstants.json}";
  static String _googleMapRequestUrl(String baseURL, String input) =>
      "$baseURL?$input&${AppConstants.key}=$_googleMapsApiKey&${AppConstants.sessiontoken}=$_sessionToken";
  static String _googleMapLocationRequestUrl(
          String baseURL, String lat, String long) =>
      "${baseURL}latlng=$lat,$long&${AppConstants.key}=$_googleMapsApiKey&${AppConstants.sessiontoken}=$_sessionToken";
}
