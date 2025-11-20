import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/student_provider.dart';
import '../google_sign_in.dart';
import 'create_pass_screen.dart';
import 'history_screen.dart';
import 'scanner_demo_screen.dart';

class ButtonPage extends StatelessWidget {
  const ButtonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final studentProvider = Provider.of<StudentProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final theme = Theme.of(context);
    
    // Extract first name from email or use full name
    final student = studentProvider.student;
    String firstName = 'Student';
    if (student != null && student.email.isNotEmpty) {
      // Extract name before @ from email (e.g., h20250167 from h20250167@pilani.bits-pilani.ac.in)
      final emailName = student.email.split('@').first;
      firstName = student.name.isNotEmpty ? student.name.split(' ').first : emailName;
    }

    // ✅ Fix dark mode background issue
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.black, Colors.grey.shade900]
              : [Colors.white, const Color(0xFFF7F7F7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // ✅ ensures gradient visible
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ✅ Welcome Message with student email
                Column(
                  children: [
                    Text(
                      'Welcome, $firstName! 👋',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    if (student != null)
                      Text(
                        student.email,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
                const SizedBox(height: 35),

                _buildMenuButton(
                  context,
                  label: 'Create New Pass',
                  icon: Icons.add_circle_outline,
                  color: theme.colorScheme.primary,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreatePassScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // ✅ History Button
                _buildMenuButton(
                  context,
                  label: 'History',
                  icon: Icons.history_rounded,
                  color: theme.colorScheme.primary,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HistoryScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // ✅ Scanner Demo Button (for testing)
                _buildMenuButton(
                  context,
                  label: 'Scanner Demo',
                  icon: Icons.qr_code_scanner,
                  color: Colors.purple,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ScannerDemoScreen()),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // ✅ Sign Out Button
                _buildMenuButton(
                  context,
                  label: 'Sign Out',
                  icon: Icons.logout_rounded,
                  color: Colors.red,
                  onPressed: () async {
                    final googleProvider = Provider.of<GoogleSignInProvider>(
                        context,
                        listen: false);
                    await googleProvider.logout();
                    if (context.mounted) {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                ),

                const SizedBox(height: 40),
                Text(
                  'BITS Digital Gate Pass • v1.0',
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ElevatedButton.icon(
      icon: Icon(icon, size: 24),
      label: Text(label, style: const TextStyle(fontSize: 16)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        elevation: isDark ? 3 : 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onPressed,
    );
  }
}
