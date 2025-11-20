import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';

class GoogleSignInProvider extends ChangeNotifier {
  final googleSignIn = GoogleSignIn(
    scopes: ['email'],
    // iOS client ID from GoogleService-Info.plist
    clientId: '908035215845-2l44uuiu5jhse9ipvudldosojnagim6j.apps.googleusercontent.com',
  );
  GoogleSignInAccount? _user;

  GoogleSignInAccount? get user => _user;

  Future<void> googleLogin(BuildContext context) async {
    try {
      debugPrint('🔵 Starting Google Sign-In...');
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('⚠️ User cancelled sign-in');
        return; // User cancelled
      }
      debugPrint('✅ Google Sign-In successful: ${googleUser.email}');
      _user = googleUser;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      // ✅ Allow only official BITS emails
      if (user == null ||
          !user.email!.toLowerCase().endsWith('@pilani.bits-pilani.ac.in')) {
        await FirebaseAuth.instance.signOut();
        await googleSignIn.signOut();
        throw Exception(
            'Please use your official @pilani.bits-pilani.ac.in email.');
      }

      // ✅ Load student info from Firebase automatically
      if (context.mounted) {
        Provider.of<StudentProvider>(context, listen: false).loadFromFirebase();
      }

      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('❌ Google Sign-in error: $e');
      debugPrint('Stack trace: $stackTrace');
      
      // Sign out on error to clean up state
      try {
        await googleSignIn.signOut();
        await FirebaseAuth.instance.signOut();
      } catch (signOutError) {
        debugPrint('Error during cleanup: $signOutError');
      }
      
      rethrow;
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
