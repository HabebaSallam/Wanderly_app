import 'package:flutter/material.dart';
import 'destination.dart';
import 'flag_image.dart';

class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;

  const BucketListScreen({
    super.key,
    required this.savedDestinations,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bucket List'),
      ),
      body: savedDestinations.isEmpty
          ? const Center(
        child: Text('No favorite destinations yet!'),
      )
          : ListView.builder(
        itemCount: savedDestinations.length,
        itemBuilder: (context, index) {
          final d = savedDestinations[index];

          return ListTile(
            leading: FlagImage(url: d.flagUrl),
            title: Text(d.name),
            subtitle: Text(
              '${d.capital} • ${d.region} • Population: ${d.population}',
            ),
          );
        },
      ),
    );
  }
}