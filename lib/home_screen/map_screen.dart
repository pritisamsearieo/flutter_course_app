import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;

  LatLng _selectedPosition = LatLng(37.4219999, -122.0840575);

  //function creation to locate
  Future<void> _locateMe() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      LatLng newPos = LatLng(position.latitude, position.longitude);
      setState(() {
        _selectedPosition = newPos;
      });
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(newPos, 15));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Location permission denied")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pick a location")),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _selectedPosition,
          zoom: 14,
        ),
        onMapCreated: (controller) => mapController = controller,
        markers: {
          Marker(markerId: MarkerId('selected'), position: _selectedPosition),
        },
        onTap: (latlng) {
          setState(() {
            _selectedPosition = latlng;
          });
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          //button creation to locate user current location
          FloatingActionButton(
            heroTag: 'locate_me', //button needs the hero tag to avoid the error of multiple floating action button
            onPressed: () {
              _locateMe();
            },
            backgroundColor: Colors.orange,
            child: Icon(Icons.my_location),
          ),
          //in this way we get the current location now it needs to save to the firebase so in Poll provider class see the further implementation
          FloatingActionButton(
            heroTag: 'confirm_location',
            onPressed: () {
              Navigator.pop(context, _selectedPosition);
            },
            backgroundColor: Colors.orange,
            child: Icon(Icons.check),
          ),
        ],
      ),
    );
  }
}

//calling this screen in create Poll Screen
