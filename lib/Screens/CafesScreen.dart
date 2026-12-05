import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class Cafe {
  final String name;
  final double lat;
  final double lng;
  const Cafe({required this.name, required this.lat, required this.lng});
}

const cafes = [
  Cafe(name: 'Bean There', lat: 30.0650, lng: 31.2790),
  Cafe(name: 'The Corner Café', lat: 30.0700, lng: 31.2810),
];

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? position;
  String? error;
  bool approximate = false;
  bool locationServicesOff = false;
  bool permissionDeniedForever = false;

  bool get canOpenSettings => locationServicesOff || permissionDeniedForever;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    try {
      final p = await _determinePosition();
      final acc = await Geolocator.getLocationAccuracy();
      setState(() {
        position = p;
        approximate = acc == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      setState(() => error = 'No fix in 15 s. Try near a window.');
    } catch (e) {
      setState(() => error = '$e'); // the Future.error text
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => locationServicesOff = true);
      return Future.error('Location services are disabled.');
    }

    setState(() => locationServicesOff = false);
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    setState(() {
      permissionDeniedForever = permission == LocationPermission.deniedForever;
    });

    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied,'
        'we cannot request permissions.',
      );
    }
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  void _tryAgain() {
    setState(() {
      position = null;
      error = null;
      locationServicesOff = false;
      permissionDeniedForever = false;
    });
    _locate();
  }

  Future<void> _openSettings() async {
    if (locationServicesOff) {
      await Geolocator.openLocationSettings();
    } else if (permissionDeniedForever) {
      await Geolocator.openAppSettings();
    }
  }

  double _distanceTo(Cafe c) => Geolocator.distanceBetween(
    position!.latitude,
    position!.longitude,
    c.lat,
    c.lng,
  );

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (position == null && error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Column(
        children: [
          Text(error!),
          ElevatedButton(onPressed: _tryAgain, child: const Text('Try again')),
          if (canOpenSettings)
            TextButton(
              onPressed: _openSettings,
              child: const Text('Open settings'),
            ),
        ],
      );
    } else {
      final sorted = [...cafes]
        ..sort((a, b) => _distanceTo(a).compareTo(_distanceTo(b)));
      body = Column(
        spacing: 8.0,
        children: [
          Text('Accuracy ± ${position!.accuracy.round()}'),
          ListView.builder(
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final c = sorted[index];
              final m = _distanceTo(c);
              final km = (m / 1000).toStringAsFixed(2);
              return ListTile(
                title: Text(c.name),
                subtitle: Text('$km km away'),
                trailing: ElevatedButton(
                  onPressed: !approximate && m <= 100
                      ? () => {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Checked in at ${c.name}!')),
                          ),
                        } /* SnackBar */
                      : null,
                  child: const Text("Check In"),
                ),
              );
            },
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('Cafes near you')),
      body: body,
    );
  }
}
