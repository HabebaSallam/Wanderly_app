import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'destination.dart';
import 'db_helper.dart';

class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];

  bool isLoading = true;
  String? errorMessage;

  Future<void> load() async {
    await Future.wait([
      loadCachedDestinations(),
      fetchDestinations(),
    ]);
  }

  Future<void> loadCachedDestinations() async {
    try {
      final cached = await DBHelper.getCachedDestinations();

      if (destinations.isEmpty && cached.isNotEmpty) {
        destinations = cached;
        notifyListeners();
      }
    } catch (e) {
      print('Cache loading error: $e');
    }
  }

  Future<void> fetchDestinations() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await Dio().get(
        'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code',
      );

      final List data = response.data as List;

      final fresh = data
          .map(
            (element) => Destination.fromJson(
          element as Map<String, dynamic>,
        ),
      )
          .toList();

      destinations = fresh;
      errorMessage = null;
      notifyListeners();

      try {
        await DBHelper.cacheDestinations(fresh);
      } catch (e) {
        print('Cache saving error: $e');
      }
    } catch (e) {
      print('API error: $e');
      errorMessage = 'Failed to load destinations.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}