import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentModel {
  final String name;
  final String email;
  final String rollNo;

  StudentModel({
    required this.name,
    required this.email,
    required this.rollNo,
  });
}

class StudentProvider extends ChangeNotifier {
  StudentModel? _student;

  StudentModel? get student => _student;

  /// ✅ Fetch and set data from Firebase user
  void loadFromFirebase() {
    final user = FirebaseAuth.instance.currentUser;
    print('🔍 StudentProvider.loadFromFirebase() called');
    print('🔍 Firebase user: ${user?.email}');
    print('🔍 Display name: ${user?.displayName}');
    
    if (user != null) {
      // Try to extract roll number from email (if format like h20250167@pilani.bits-pilani.ac.in)
      final rollNo = _extractRollFromEmail(user.email ?? '');
      
      // Get name: prefer displayName, fallback to email username part
      String name;
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        name = user.displayName!;
      } else if (user.email != null) {
        // Extract the part before @ and capitalize it
        final emailPart = user.email!.split('@')[0];
        name = emailPart.toUpperCase(); // e.g., h20250167@... -> H20250167
      } else {
        name = 'Student';
      }
      
      _student = StudentModel(
        name: name,
        email: user.email ?? 'No Email',
        rollNo: rollNo,
      );
      
      print('✅ Student loaded: ${_student?.name}, ${_student?.rollNo}, ${_student?.email}');
      notifyListeners();
    } else {
      print('❌ No Firebase user found');
    }
  }

  /// Helper to derive roll number automatically
  String _extractRollFromEmail(String email) {
    // Match patterns like h20250167, f20220123, etc.
    final match = RegExp(r'([hf]\d{8})', caseSensitive: false).firstMatch(email.toLowerCase());
    final rollNo = match != null ? match.group(1)!.toUpperCase() : 'N/A';
    print('🔍 Extracted roll number from $email: $rollNo');
    return rollNo;
  }

  void clearStudent() {
    _student = null;
    notifyListeners();
  }
}
