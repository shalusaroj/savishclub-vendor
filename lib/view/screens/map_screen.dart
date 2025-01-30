import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:savishclub_vendor/view/screens/auth_screen/sinup_screen.dart';

class LocationPickerScreen extends StatefulWidget {
  final Function(double latitude, double longitude) onLocationPicked;

  const LocationPickerScreen({required this.onLocationPicked});

  @override
  _LocationPickerScreenState createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late GoogleMapController _controller;
  LatLng _selectedLocation = LatLng(20.5937, 78.9629); // Default to India
  bool _isLoading = true;
  bool _locationPermissionGranted = false;
  bool _locationServicesEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkLocationPermissions();
  }

  Future<void> _checkLocationPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // Check if location services are enabled
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await _showLocationDialog(
          title: "Location Services Disabled",
          message: "Please enable location services to proceed.",
          actionLabel: "Enable Location",
          onAction: Geolocator.openLocationSettings,
        );
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          await _showLocationDialog(
            title: "Permission Denied",
            message: "Please grant location permission to proceed.",
            actionLabel: "Grant Permission",
            onAction: Geolocator.openAppSettings,
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await _showLocationDialog(
          title: "Permission Permanently Denied",
          message: "Please enable it in app settings.",
          actionLabel: "Open App Settings",
          onAction: Geolocator.openAppSettings,
        );
        return;
      }

      // Location services and permission granted, now fetch the user's position
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
        _locationPermissionGranted = true;
        _locationServicesEnabled = true;
      });
      print("Current location: $_selectedLocation");
    } catch (e) {
      print("Error in permissions: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showLocationDialog({
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onAction();
            },
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _controller = controller;
  }

  void _onMarkerDragEnd(LatLng newPosition) {
    setState(() {
      _selectedLocation = newPosition;
    });
    print("Marker updated to: $_selectedLocation");

    // Update camera position to center on the new marker position
    _controller.animateCamera(
      CameraUpdate.newLatLng(_selectedLocation),
    );
  }

  void _confirmLocation() {
    // Print latitude and longitude to the console
    print("Selected Location: Latitude: ${_selectedLocation.latitude}, Longitude: ${_selectedLocation.longitude}");

    // Send the selected location to the next screen or callback
    widget.onLocationPicked(_selectedLocation.latitude, _selectedLocation.longitude);

    // Navigate to another screen (for example, the details screen) after confirmation
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick Your Location')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _locationServicesEnabled && _locationPermissionGranted
          ? Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _selectedLocation,
              zoom: 15,
            ),
            markers: {
              Marker(
                markerId: MarkerId('selected-location'),
                position: _selectedLocation,
                draggable: true, // Make the marker draggable
                onDragEnd: _onMarkerDragEnd, // Handle the drag end event
              ),
            },
          ),
          Positioned(
            bottom: 10,
            left: 10,
            child: ElevatedButton(
              onPressed: _confirmLocation,
              child: const Text('Confirm Location'),
            ),
          ),
        ],
      )
          : const Center(child: Text("Unable to load map")),
    );
  }
}
