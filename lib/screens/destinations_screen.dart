
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'calibration_store.dart';
import 'flag_image.dart';
import 'destination_web_screen.dart';
import 'bucket_list_screen.dart';
import 'destinations_view_model.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';
import 'sign_out_button.dart';
import 'cafes_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() =>
      _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  late DestinationsViewModel viewModel;

  // Shake detection variables
  StreamSubscription<AccelerometerEvent>? _shakeSub;

  List<double> _offsets = [0.0, 0.0, 0.0];

  static const double _shakeThreshold = 3.0;

  DateTime? _lastShakeTime;

  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();

    viewModel = DestinationsViewModel();
    viewModel.load();

    _initializeShakeDetection();
  }

  // Load calibration offsets and start listening to the accelerometer.
  Future<void> _initializeShakeDetection() async {
    try {
      _offsets = await CalibrationStore.load();
    } catch (error) {
      debugPrint('Could not load calibration: $error');
    }

    if (!mounted) return;

    _shakeSub = accelerometerEventStream().listen(
      _handleAccelerometerEvent,
      onError: (error) {
        debugPrint('Accelerometer error: $error');
      },
    );
  }

  // Detect phone shakes.
  void _handleAccelerometerEvent(AccelerometerEvent event) {
    if (!mounted) return;

    // Ignore shakes if another screen is on top.
    if (ModalRoute.of(context)?.isCurrent != true) return;

    // Ignore shakes while the dialog is open.
    if (_isDialogOpen) return;

    // Ignore shakes less than one second apart.
    final now = DateTime.now();

    if (_lastShakeTime != null &&
        now.difference(_lastShakeTime!).inMilliseconds < 1000) {
      return;
    }

    // Correct readings using calibration offsets.
    final x = event.x - _offsets[0];
    final y = event.y - _offsets[1];
    final z = event.z - _offsets[2];

    // Calculate total acceleration force.
    final force = sqrt(x * x + y * y + z * z);

    // Check if the phone is shaking.
    if ((force - 9.81).abs() > _shakeThreshold) {
      _lastShakeTime = now;
      _showSurpriseDialog();
    }
  }

  // Pick a random destination and show the surprise dialog.
  Future<void> _showSurpriseDialog() async {
    if (!mounted || viewModel.destinations.isEmpty) return;

    _isDialogOpen = true;

    final random = Random();

    var selectedDestination = viewModel.destinations[
    random.nextInt(viewModel.destinations.length)];

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Surprise Me!'),

                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FlagImage(
                      url: selectedDestination.flagUrl,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      selectedDestination.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),

                actions: [
                  TextButton(
                    onPressed: () {
                      // Pick another random destination.
                      setDialogState(() {
                        if (viewModel.destinations.length > 1) {
                          final otherDestinations =
                          viewModel.destinations
                              .where(
                                (d) =>
                            d.name !=
                                selectedDestination.name,
                          )
                              .toList();

                          selectedDestination =
                          otherDestinations[
                          random.nextInt(
                            otherDestinations.length,
                          )
                          ];
                        } else {
                          selectedDestination =
                          viewModel.destinations[
                          random.nextInt(
                            viewModel.destinations.length,
                          )
                          ];
                        }
                      });
                    },
                    child: const Text('Shake again'),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      // Save destination to the Bucket List.
                      viewModel.toggleFavorite(
                        selectedDestination.name,
                      );

                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Save to Bucket List'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      _isDialogOpen = false;
    }
  }

  @override
  void dispose() {
    _shakeSub?.cancel();

    viewModel.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Destinations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.groups),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BuddiesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.local_cafe),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CafesScreen(),
                ),
              );
            },
          ),

          // Profile navigation: reload calibration when returning.
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );

              // Reload offsets in case the user recalibrated.
              if (!mounted) return;

              try {
                final savedOffsets = await CalibrationStore.load();

                if (!mounted) return;

                setState(() {
                  _offsets = savedOffsets;
                });
              } catch (error) {
                debugPrint('Could not reload calibration: $error');
              }
            },
          ),

          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BucketListScreen(
                    savedDestinations: viewModel.destinations
                        .where(
                          (d) => viewModel.favoriteNames.contains(d.name),
                    )
                        .toList(),
                  ),
                ),
              );
            },
          ),

          const SignOutButton(),
        ],
      ),

      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          if (viewModel.destinations.isNotEmpty) {
            return ListView.builder(
              itemCount: viewModel.destinations.length,
              itemBuilder: (context, index) {
                final d = viewModel.destinations[index];

                return ListTile(
                  leading: FlagImage(url: d.flagUrl),

                  title: Text(d.name),

                  subtitle: Text(
                    '${d.capital} • ${d.region} • Population: ${d.population}',
                  ),

                  trailing: IconButton(
                    icon: Icon(
                      viewModel.favoriteNames.contains(d.name)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: viewModel.favoriteNames.contains(d.name)
                          ? Colors.pink
                          : Colors.grey,
                    ),
                    onPressed: () {
                      viewModel.toggleFavorite(d.name);
                    },
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DestinationWebScreen(
                          name: d.name,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          } else if (viewModel.errorMessage != null) {
            return Center(
              child: Text(viewModel.errorMessage!),
            );
          } else {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
        },
      ),
    );
  }
}
