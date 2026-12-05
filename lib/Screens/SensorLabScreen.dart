import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/calibration_store.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> offsets = [0, 0, 0];
  late final Stream<AccelerometerEvent> _accel;
  bool _calibrating = false;

  @override
  void initState() {
    super.initState();
    _accel = accelerometerEventStream();
    _loadOffsets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sensors Lab')),
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          spacing: 10.0,
          children: [
            Text(
              'Accelerometer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            StreamBuilder<AccelerometerEvent>(
              stream: _accel,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for accelerometer data...');
                }
                final a = snapshot.data!;
                return Text(
                  'X: ${(a.x - 0).toStringAsFixed(2)} '
                  'Y: ${(a.y - 0).toStringAsFixed(2)} '
                  'Z: ${(a.z - 9.8).toStringAsFixed(2)} ',
                );
              },
            ),
            Text(
              'Gyroscope',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            StreamBuilder<GyroscopeEvent>(
              stream: gyroscopeEventStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for gyroscope data...');
                }
                final a = snapshot.data!;
                return Text(
                  'X: ${a.x.toStringAsFixed(2)} '
                  'Y: ${a.y.toStringAsFixed(2)} '
                  'Z: ${a.z.toStringAsFixed(2)} ',
                );
              },
            ),
            ElevatedButton(
              onPressed: _calibrating ? null : _calibrate,
              child: _calibrating
                  ? CircularProgressIndicator()
                  : Text('Calibrate Sensors'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadOffsets() async {
    final saved = await CalibrationStore.load();
    if (!mounted) return;
    setState(() => offsets = saved);
  }

  Future<void> _calibrate() async {
    setState(() => _calibrating = true);
    try {
      final samples = await _accel
          .take(50)
          .timeout(const Duration(seconds: 5))
          .toList();
      final n = samples.length;
      double sx = 0, sy = 0, sz = 0;
      for (var s in samples) {
        sx += s.x;
        sy += s.y;
        sz += s.z;
      }
      final newOffsets = [sx / n - 0, sy / n - 0, sz / n - 9.8];
      await CalibrationStore.save(newOffsets);
    } on TimeoutException {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No sensor data...')));
    } finally {
      setState(() => _calibrating = false);
    }
  }
}
