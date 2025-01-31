import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationPickerScreen extends StatefulWidget {
  final Function(double latitude, double longitude) onLocationPicked;
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationPickerScreen({
    Key? key,
    required this.onLocationPicked,
    this.initialLatitude,
    this.initialLongitude,
  }) : super(key: key);

  @override
  _LocationPickerScreenState createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late GoogleMapController _controller;
  LatLng _selectedLocation = const LatLng(20.5937, 78.9629); // Default to India
  bool _isLoading = true;
  bool _locationPermissionGranted = false;
  bool _locationServicesEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkLocationPermissions();
  }

  /// Handles location permission checks and updates the state accordingly.
  Future<void> _checkLocationPermissions() async {
    setState(() => _isLoading = true);
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await _showLocationDialog(
        title: "Location Services Disabled",
        message: "Please enable location services.",
        actionLabel: "Enable",
        onAction: Geolocator.openLocationSettings,
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      await _showLocationDialog(
        title: "Permission Denied",
        message: "Please grant location permission.",
        actionLabel: "Open Settings",
        onAction: Geolocator.openAppSettings,
      );
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      await _showLocationDialog(
        title: "Permission Denied Forever",
        message: "Enable location in app settings.",
        actionLabel: "Open Settings",
        onAction: Geolocator.openAppSettings,
      );
      return;
    }

    // If permissions are granted, get current location
    _fetchCurrentLocation();
  }

  /// Fetches and updates the user's current location.
  Future<void> _fetchCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
        _locationPermissionGranted = true;
        _locationServicesEnabled = true;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error fetching location: $e");
    }
  }

  /// Displays an alert dialog for location settings or permissions.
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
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
    setState(() => _selectedLocation = newPosition);
    print("Marker updated to: $_selectedLocation");

    _controller.animateCamera(CameraUpdate.newLatLng(_selectedLocation));
  }

  void _confirmLocation() {
    print("Selected Location: Latitude: ${_selectedLocation.latitude}, Longitude: ${_selectedLocation.longitude}");
    widget.onLocationPicked(_selectedLocation.latitude, _selectedLocation.longitude);
  }

  @override
  Widget build(BuildContext context) {
    // If initial coordinates are provided, use them, else use the current location
    final LatLng initialLocation = widget.initialLatitude != null && widget.initialLongitude != null
        ? LatLng(widget.initialLatitude!, widget.initialLongitude!)
        : _selectedLocation;

    return Scaffold(
      appBar: AppBar(title: const Text('Pick Your Location')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _locationServicesEnabled && _locationPermissionGranted
          ? Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(target: initialLocation, zoom: 15),
            markers: {
              Marker(
                markerId: const MarkerId('selected-location'),
                position: initialLocation,
                draggable: true,
                onDragEnd: _onMarkerDragEnd,
              ),
            },
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _confirmLocation,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(12)),
              child: const Text('Confirm Location', style: TextStyle(fontSize: 18)),
            ),
          ),
          Positioned(
            top: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: _fetchCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      )
          : const Center(child: Text("Location services are disabled or permission denied.")),
    );
  }
}
