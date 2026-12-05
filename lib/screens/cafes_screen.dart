import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'cafe.dart';

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? _position;
  String? _error;
  bool _approximate = false;

  bool _showSettingsButton = false;
  bool _locationServiceOff = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  // Get the phone's current location.
  Future<void> _loadLocation() async {
    setState(() {
      _position = null;
      _error = null;
      _showSettingsButton = false;
      _locationServiceOff = false;
    });

    try {
      final position = await _determinePosition();

      final accuracyStatus =
      await Geolocator.getLocationAccuracy();

      if (!mounted) return;

      setState(() {
        _position = position;
        _approximate =
            accuracyStatus == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        _error = 'Location request timed out. Please try again.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    }
  }

  // Check location service and permissions.
  Future<Position> _determinePosition() async {
    // Check 1: Is location service enabled?
    bool serviceEnabled =
    await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      _locationServiceOff = true;
      _showSettingsButton = true;

      throw Exception('Location services are disabled.');
    }

    // Check 2: Check location permission.
    LocationPermission permission =
    await Geolocator.checkPermission();

    // Check 3: Request permission if denied.
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    // Check 4: Handle permanently denied permission.
    if (permission == LocationPermission.deniedForever) {
      _showSettingsButton = true;

      throw Exception(
        'Location permissions are permanently denied. '
            'Please enable them in settings.',
      );
    }

    // Get current position with a 15-second timeout.
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  // Open the appropriate settings page.
  Future<void> _openSettings() async {
    if (_locationServiceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  // Calculate distance from the current position to a cafe.
  double _distanceTo(Cafe cafe) {
    return Geolocator.distanceBetween(
      _position!.latitude,
      _position!.longitude,
      cafe.lat,
      cafe.lng,
    );
  }

  // Check in at a cafe.
  void _checkIn(Cafe cafe) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Checked in at ${cafe.name}!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cafes Near You'),
      ),
      body: _position == null && _error == null
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _error != null
          ? _buildError()
          : _buildCafeList(),
    );
  }

  // Display location errors and retry options.
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off,
              size: 50,
            ),

            const SizedBox(height: 16),

            Text(
              _error!,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loadLocation,
              child: const Text('Try again'),
            ),

            if (_showSettingsButton)
              TextButton(
                onPressed: _openSettings,
                child: const Text('Open settings'),
              ),
          ],
        ),
      ),
    );
  }

  // Display cafes sorted by distance.
  Widget _buildCafeList() {
    final sortedCafes = [...cafes];

    sortedCafes.sort(
          (a, b) => _distanceTo(a).compareTo(_distanceTo(b)),
    );

    return Column(
      children: [
        // Location accuracy information.
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location accuracy: '
                    '±${_position!.accuracy.toStringAsFixed(1)} metres',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (_approximate) ...[
                const SizedBox(height: 8),

                const Text(
                  'Warning: You chose Approximate location. '
                      'Check In needs Precise.',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),

        const Divider(height: 1),

        // Cafe list.
        Expanded(
          child: ListView.builder(
            itemCount: sortedCafes.length,
            itemBuilder: (context, index) {
              final cafe = sortedCafes[index];

              final distance = _distanceTo(cafe);

              final distanceInKm = distance / 1000;

              final canCheckIn =
                  distance <= 100 && !_approximate;

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.local_cafe,
                    size: 32,
                  ),

                  title: Text(cafe.name),

                  subtitle: Text(
                    '${distanceInKm.toStringAsFixed(2)} km away',
                  ),

                  trailing: ElevatedButton(
                    onPressed: canCheckIn
                        ? () => _checkIn(cafe)
                        : null,
                    child: const Text('Check In'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
