import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GoogleSignInProvider extends ChangeNotifier {
  final GoogleSignIn googleSignIn = GoogleSignIn();
  GoogleSignInAccount? _user;

  GoogleSignInAccount? get user => _user;

  Future<void> googleLogin() async {
    try {
      // 1️⃣ Ask user to pick an account
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return; // user cancelled
      _user = googleUser;

      // 2️⃣ Authenticate with Firebase
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final user = userCredential.user;

      // 3️⃣ Restrict to BITS domain
      if (user == null ||
          !user.email!.toLowerCase().endsWith('@pilani.bits-pilani.ac.in')) {
        // Immediately revoke access
        await FirebaseAuth.instance.signOut();
        await googleSignIn.signOut();

        throw Exception(
          'Please sign in using your official BITS Pilani email address.',
        );
      }

      // 4️⃣ If valid, continue
      notifyListeners();
    } catch (e) {
      debugPrint('Google sign-in failed: $e');
      rethrow; // rethrow for UI to handle
    }
  }

  Future<void> logout() async {
    try {
      await googleSignIn.signOut();
      await FirebaseAuth.instance.signOut();
      _user = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Logout failed: $e');
    }
  }
}
