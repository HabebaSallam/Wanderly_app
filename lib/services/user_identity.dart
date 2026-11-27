import 'package:firebase_auth/firebase_auth.dart';

class UserIdentity {
  static String? get id => FirebaseAuth.instance.currentUser?.uid;

  static bool isSignedUp() => id != null;
}
