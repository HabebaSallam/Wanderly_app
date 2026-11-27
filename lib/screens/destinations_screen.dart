import 'package:flutter/material.dart';
import 'flag_image.dart';
import 'destination_web_screen.dart';
import 'bucket_list_screen.dart';
import 'destinations_view_model.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() =>
      _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  late DestinationsViewModel viewModel;

  @override
  void initState() {
    super.initState();

    viewModel = DestinationsViewModel();
    viewModel.load();
  }

  @override
  void dispose() {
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
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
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