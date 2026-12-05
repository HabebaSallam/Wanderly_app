import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import 'user_identity.dart';

class PresenceService {
  static StreamSubscription<DatabaseEvent>? _connectedSub;

  static DatabaseReference? get _ref {
    final id = UserIdentity.id;
    if (id == null) return null;
    return FirebaseDatabase.instance.ref('status/$id');
  }

  static Map<String, Object> _status(String state) => {
        'state': state,
        'lastSeen': ServerValue.timestamp,
      };

  static Future<void> start() async {
    await _connectedSub?.cancel();

    _connectedSub = FirebaseDatabase.instance
        .ref('.info/connected')
        .onValue
        .listen((event) async {
      if (event.snapshot.value != true) return;

      final ref = _ref;
      if (ref == null) return;

      try {
        await ref.onDisconnect().set(_status('offline'));
        await ref.set(_status('online'));
      } catch (e) {
        print('Presence error: $e');
      }
    });
  }

  static Future<void> setOnline() async {
    if (_connectedSub == null) {
      if (UserIdentity.isSignedUp()) await start();
      return;
    }
    await _ref?.set(_status('online'));
  }

  static Future<void> setOffline() async {
    await _ref?.set(_status('offline'));
  }

  static Future<void> stop() async {
    await _connectedSub?.cancel();
    _connectedSub = null;

    final ref = _ref;
    if (ref == null) return;

    try {
      await ref.onDisconnect().cancel();
      await ref.set(_status('offline'));
    } catch (e) {
      print('Presence error: $e');
    }
  }
}
