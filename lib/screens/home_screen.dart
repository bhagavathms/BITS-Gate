import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../google_sign_in.dart'; // adjust path if file is inside lib/
import 'button_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // 🌈 White gradient wrapper used across screens
  Widget _scaffoldWithGradient({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Color(0xFFF7F7F7)], // subtle white gradient
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _scaffoldWithGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          // ✅ Listen to Firebase auth state
          child: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              // 🔄 Waiting for Firebase response
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasData) {
                return const ButtonPage();
              } else if (snapshot.hasError) {
                return const Center(child: Text("Something went wrong"));
              }
              // ❌ User not logged in → show login UI
              else {
                return _buildLoginUI(context);
              }
            },
          ),
        ),
      ),
    );
  }

  // 🔹 Login UI Widget
  Widget _buildLoginUI(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/bits_logo.png', height: 120),
            const SizedBox(height: 18),
            const Text(
              'BITS GATE',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 36),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
              ),
              icon: FaIcon(FontAwesomeIcons.google, color: Colors.red[700]),
              label: const Text('BITS email login'),
              onPressed: () async {
                final provider = Provider.of<GoogleSignInProvider>(
                  context,
                  listen: false,
                );

                try {
                  await provider.googleLogin();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceFirst('Exception: ', ''),
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
