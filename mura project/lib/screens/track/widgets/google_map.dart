import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mura/models/track_model.dart';
import 'package:mura/widgets/loading_indicator.dart';

class TrackGoogleMap extends StatelessWidget {
  const TrackGoogleMap({
    super.key,
    required this.mapWidth,
    required this.mapHeight,
    required this.initialPosition,
    required this.zoom,
    required this.circle,
    required this.onMapCreated,
    required this.previousPage,
    this.onCameraMoves,
    this.isAddressFinder = false, 
    this.mapType = MapType.normal,
  });

  final MapType mapType;
  final bool isAddressFinder;
  final double mapWidth;
  final double mapHeight;
  final LatLng? initialPosition;
  final double zoom;
  final Circle? circle;
  final Function onMapCreated;
  final String previousPage;
  final Function(CameraPosition  cameraPositon)? onCameraMoves;

  @override
  Widget build(BuildContext context) {
    TrackModel trackModel = TrackModel.of(context);

    return Positioned(
      width: mapWidth,
      child: initialPosition != null 
        ? SizedBox(
            height: mapHeight,
            child: GoogleMap(    
              onCameraMove: (position){
                  if (onCameraMoves != null) {
                    onCameraMoves!(position);
                  }
              },         
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top *.85,),
              myLocationEnabled: !isAddressFinder,
              zoomControlsEnabled: false,
              mapType: mapType,
              initialCameraPosition: CameraPosition(
                target: initialPosition!,
                zoom: zoom
              ), 
              circles: {if (circle!= null) circle!},
              markers: trackModel.markers,
              polylines: trackModel.polylines,
              onMapCreated: (controller) => onMapCreated(controller),
              trafficEnabled: true,
            )
          ) 
        : Container(
            height: mapHeight,
            alignment: Alignment.center, 
            child: LoadingIndicator()
          )
    );
  }
}