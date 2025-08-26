import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http; // REQUIRED for IP geolocation
import 'dart:convert';

import '../../widgets/NoInternetScreen.dart';
import 'helper/hasInternetConnection.dart'; // For json decoding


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
  bool _locationPermissionGranted = false; // Indicates if precise permission is granted
  bool _locationServicesEnabled = false; // Indicates if device location services are on

  @override
  void initState() {
    super.initState();
    _checkLocationPermissions();

  }

  Future<void> _checkLocationPermissions() async {
    setState(() => _isLoading = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    _locationServicesEnabled = serviceEnabled; // Update internal state

    if (!serviceEnabled) {
      await _showLocationDialog(
        title: "Location Services Disabled",
        message: "Please enable location services for precise location. A general location based on your IP will be used otherwise.",
        actionLabel: "Enable Settings",
        onAction: Geolocator.openLocationSettings,
        onCancel: () async {
          // If user cancels the dialog for disabled services, try IP lookup
          await _fetchLocationFromIp();

        },
      );
      if (!_locationServicesEnabled || _isLoading) { // _isLoading check prevents double call if IP lookup already ran
        await _fetchLocationFromIp();
      }
      return; // Exit after handling disabled services
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      // Permission denied or denied forever, update state and try IP lookup
      _locationPermissionGranted = false; // Update internal state
      await _showLocationDialog(
        title: "Location Permission Required",
        message: "Please grant location permission for precise location. Otherwise, a general location based on your IP will be used.",
        actionLabel: "Open Settings",
        onAction: Geolocator.openAppSettings,
        onCancel: () async {
          // If user cancels the dialog for denied permission, try IP lookup
          await _fetchLocationFromIp();
        },
      );
      if (!_locationPermissionGranted || _isLoading) { // _isLoading check prevents double call if IP lookup already ran
        await _fetchLocationFromIp();
      }
      return; // Exit after handling denied permissions
    }

    _locationPermissionGranted = true; // Update internal state
    await _fetchCurrentLocation();
  }


  Future<void> _fetchCurrentLocation() async {

    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);
              _fetchCurrentLocation();
            },
          ),
        ),
      );
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
        _locationPermissionGranted = true;
        _locationServicesEnabled = true;
      });
      // Animate camera to the fetched location after it's set
      _controller.animateCamera(CameraUpdate.newLatLngZoom(_selectedLocation, 15));
    } catch (e) {
      print("Error fetching precise location: $e");
      // Fallback to IP lookup if precise location fails for some reason
      await _fetchLocationFromIp();
    }
  }

  /// Fetches and updates the user's location based on IP address as a fallback.
  /// Requires the 'http' package.
  Future<void> _fetchLocationFromIp() async {

    if (!await hasInternetConnection()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NoInternetScreen(
            onRetry: () {
              Navigator.pop(context);
              _fetchLocationFromIp();
            },
          ),
        ),
      );
      return;
    }

    // Only attempt IP lookup if not already loading a precise location
    if (!_locationPermissionGranted && _isLoading) {
      setState(() => _isLoading = true); // Ensure loading state is true
      try {
        // Using ipapi.co as an example. Be mindful of its terms of service and rate limits.
        // For production apps, consider a more robust solution or your own backend service.
        final response = await http.get(Uri.parse('https://ipapi.co/json/'));
        if (response.statusCode == 200) {
          final Map<String, dynamic> data = json.decode(response.body);
          final double lat = data['latitude'] ?? 20.5937; // Default if null
          final double lon = data['longitude'] ?? 78.9629; // Default if null

          setState(() {
            _selectedLocation = LatLng(lat, lon);
            _isLoading = false;
            _locationPermissionGranted = false; // Confirm precise permission NOT granted
            _locationServicesEnabled = true; // Still allowing map to show
          });
          print("Location from IP: $_selectedLocation");
          // Animate camera to the IP-based location with a wider zoom
          _controller.animateCamera(CameraUpdate.newLatLngZoom(_selectedLocation, 10));
        } else {
          throw Exception('Failed to load IP location: ${response.statusCode}');
        }
      } catch (e) {
        setState(() => _isLoading = false);
        print("Error fetching location from IP: $e");
        // Fallback to default India location if IP lookup also fails
        setState(() {
          _selectedLocation = const LatLng(20.5937, 78.9629); // Default to India
          _isLoading = false;
          _locationPermissionGranted = false;
          _locationServicesEnabled = true; // Still allow map to show default
        });
      }
    } else {
      // If precise permission was granted or _isLoading is false (meaning something else handled it),
      // no need to run IP lookup. Just set _isLoading to false if it's still true.
      if (_isLoading) {
        setState(() => _isLoading = false);
      }
    }
  }


  /// Displays an alert dialog for location settings or permissions.
  Future<void> _showLocationDialog({
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    VoidCallback? onCancel, // Added optional onCancel callback
  }) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87, // Dark background for the dialog
        title: Text(
          title,
          style: const TextStyle(color: Color(0xFFFFD700)), // Gold color for the title
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white70), // Slightly subdued white for message
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onCancel?.call(); // Call onCancel if provided
            },
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white54), // Lighter white for cancel button
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onAction();
            },
            child: Text(
              actionLabel,
              style: const TextStyle(color: Color(0xFFFFD700)), // Gold color for action button
            ),
          ),
        ],
        // Optional: You can add a golden border
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color(0xFFFFD700), width: 1.5), // Golden border
        ),
      ),
    );
    // After dialog closes (either by action or outside tap),
    // ensure _isLoading is handled, potentially by triggering IP lookup.
    // This is a safety net if onCancel wasn't explicitly called.
    if (_isLoading) {
      await _fetchLocationFromIp();
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _controller = controller;
    // Animate camera to initial location only after map is created and data is loaded
    if (!_isLoading) {
      _controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          widget.initialLatitude != null && widget.initialLongitude != null
              ? LatLng(widget.initialLatitude!, widget.initialLongitude!)
              : _selectedLocation,
          _locationPermissionGranted ? 15 : 10, // Higher zoom if precise, lower if IP
        ),
      );
    }
  }

  void _onMarkerDragEnd(LatLng newPosition) {
    setState(() => _selectedLocation = newPosition);
    print("Marker updated to: $_selectedLocation");
    _controller.animateCamera(CameraUpdate.newLatLng(_selectedLocation));
  }

  void _confirmLocation() {
    print("Selected Location: Latitude: ${_selectedLocation.latitude}, Longitude: ${_selectedLocation.longitude}");
    widget.onLocationPicked(_selectedLocation.latitude, _selectedLocation.longitude);
    Navigator.of(context).pop(); // Assuming this screen is pushed and should be popped
  }

  @override
  Widget build(BuildContext context) {
    // Determine the initial location for the map and marker display
    final LatLng displayInitialLocation = widget.initialLatitude != null && widget.initialLongitude != null
        ? LatLng(widget.initialLatitude!, widget.initialLongitude!)
        : _selectedLocation;

    return Scaffold(
      appBar: AppBar(title:  Text('Pick Your Location')),
      body: _isLoading
          ?  Center(child: CircularProgressIndicator(color: Color(0xFFFEEB89),))
          : Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: displayInitialLocation,
              zoom: _locationPermissionGranted ? 15 : 10, // Adjust zoom based on accuracy
            ),
            markers: {
              Marker(
                markerId: const MarkerId('selected-location'),
                position: displayInitialLocation, // Marker starts at either initial, precise, or IP
                draggable: true,
                onDragEnd: _onMarkerDragEnd,
              ),
            },
            // Enable my location button if precise permissions are granted
            myLocationButtonEnabled: _locationServicesEnabled && _locationPermissionGranted,
            myLocationEnabled: _locationServicesEnabled && _locationPermissionGranted,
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
          // Floating action button to re-fetch current location (only if precise)
          if (_locationServicesEnabled && _locationPermissionGranted)
            Positioned(
              top: 20,
              right: 20,
              child: FloatingActionButton(
                onPressed: _fetchCurrentLocation, // This will try to get precise location
                child: const Icon(Icons.my_location),
              ),
            ),
          // Informative message when precise location isn't available
          if (!_locationPermissionGranted && !_isLoading) // Show only if not loading and permission not granted
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Card(
                color: Colors.white70,
                elevation: 4,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Precise location not available. Using general location based on IP. You can drag the marker.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red[700], fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}