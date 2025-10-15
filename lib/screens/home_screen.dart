import 'package:flutter/material.dart';
import 'button_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // White gradient background widget used across screens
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
          child: Center(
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
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    ),
                    icon: const Icon(Icons.email_outlined),
                    label: const Text('BITS email login'),
                    onPressed: () {
                      // placeholder: go to 2nd page
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ButtonPage()));
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
