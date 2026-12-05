
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'calibration_store.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  late final Stream<AccelerometerEvent> _accelerometerStream;
  late final Stream<GyroscopeEvent> _gyroscopeStream;

  List<double> offsets = [0.0, 0.0, 0.0];

  bool _isCalibrating = false;

  StreamSubscription<AccelerometerEvent>? _calibrationSubscription;
  Timer? _calibrationTimer;

  @override
  void initState() {
    super.initState();

    // Create the sensor streams only once.
    _accelerometerStream = accelerometerEventStream();
    _gyroscopeStream = gyroscopeEventStream();

    // Load previously saved calibration values.
    _loadCalibration();
  }

  Future<void> _loadCalibration() async {
    final savedOffsets = await CalibrationStore.load();

    if (!mounted) return;

    setState(() {
      offsets = savedOffsets;
    });
  }

  Future<void> _calibrateSensors() async {
    setState(() {
      _isCalibrating = true;
    });

    final List<AccelerometerEvent> samples = [];

    // Collect accelerometer readings.
    _calibrationSubscription = _accelerometerStream.listen(
          (event) {
        samples.add(event);

        if (samples.length == 50) {
          _finishCalibration(samples);
        }
      },
      onError: (error) {
        _handleCalibrationFailure(
          'Could not collect sensor data.',
        );
      },
    );

    // Stop waiting if 50 samples are not collected in 5 seconds.
    _calibrationTimer = Timer(
      const Duration(seconds: 5),
          () {
        if (samples.length < 50) {
          _handleCalibrationFailure(
            'Calibration timed out. Please try again.',
          );
        }
      },
    );
  }

  Future<void> _finishCalibration(
      List<AccelerometerEvent> samples,
      ) async {
    _calibrationTimer?.cancel();
    _calibrationTimer = null;

    await _calibrationSubscription?.cancel();
    _calibrationSubscription = null;

    // Calculate the average for each axis.
    double avgX = 0;
    double avgY = 0;
    double avgZ = 0;

    for (final sample in samples) {
      avgX += sample.x;
      avgY += sample.y;
      avgZ += sample.z;
    }

    avgX /= samples.length;
    avgY /= samples.length;
    avgZ /= samples.length;

    // Calculate calibration offsets.
    final List<double> newOffsets = [
      avgX - 0,
      avgY - 0,
      avgZ - 9.81,
    ];

    // Save the offsets.
    await CalibrationStore.save(newOffsets);

    if (!mounted) return;

    setState(() {
      offsets = newOffsets;
      _isCalibrating = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sensors calibrated successfully!'),
      ),
    );
  }

  Future<void> _handleCalibrationFailure(String message) async {
    _calibrationTimer?.cancel();
    _calibrationTimer = null;

    await _calibrationSubscription?.cancel();
    _calibrationSubscription = null;

    if (!mounted) return;

    setState(() {
      _isCalibrating = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {
    _calibrationTimer?.cancel();
    _calibrationSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Lab'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Accelerometer',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              StreamBuilder<AccelerometerEvent>(
                stream: _accelerometerStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text(
                      'Waiting for accelerometer data...',
                    );
                  }

                  final event = snapshot.data!;

                  return Text(
                    'X: ${(event.x - offsets[0]).toStringAsFixed(2)}\n'
                        'Y: ${(event.y - offsets[1]).toStringAsFixed(2)}\n'
                        'Z: ${(event.z - offsets[2]).toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18),
                  );
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Current Calibration Offsets:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                'X: ${offsets[0].toStringAsFixed(2)}\n'
                    'Y: ${offsets[1].toStringAsFixed(2)}\n'
                    'Z: ${offsets[2].toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                  _isCalibrating ? null : _calibrateSensors,
                  child: Text(
                    _isCalibrating
                        ? 'Calibrating...'
                        : 'Calibrate Sensors',
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Gyroscope',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              StreamBuilder<GyroscopeEvent>(
                stream: _gyroscopeStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text(
                      'Waiting for gyroscope data...',
                    );
                  }

                  final event = snapshot.data!;

                  return Text(
                    'X: ${event.x.toStringAsFixed(2)}\n'
                        'Y: ${event.y.toStringAsFixed(2)}\n'
                        'Z: ${event.z.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
