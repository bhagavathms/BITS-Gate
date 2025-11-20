import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gate_pass_model.dart';

/// Local Storage Service - Works without MongoDB
/// Stores passes locally on the device
/// Can be replaced with MongoDB later
class LocalStorageService {
  static const String _passesKey = 'gate_passes';

  /// Save a new gate pass locally
  Future<void> saveGatePass(GatePassModel gatePass) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing passes
    final passes = await getAllPasses();
    
    // Add new pass
    passes.insert(0, gatePass); // Add to beginning (most recent first)
    
    // Save back to storage
    final passesJson = passes.map((p) => p.toJson()).toList();
    await prefs.setString(_passesKey, jsonEncode(passesJson));
  }

  /// Get all passes
  Future<List<GatePassModel>> getAllPasses() async {
    final prefs = await SharedPreferences.getInstance();
    final passesStr = prefs.getString(_passesKey);
    
    if (passesStr == null || passesStr.isEmpty) {
      return [];
    }
    
    try {
      final List<dynamic> passesJson = jsonDecode(passesStr);
      return passesJson
          .map((json) => GatePassModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error loading passes: $e');
      return [];
    }
  }

  /// Get passes by student email
  Future<List<GatePassModel>> getGatePassesByEmail(String email) async {
    final allPasses = await getAllPasses();
    return allPasses
        .where((pass) => pass.student.email == email)
        .toList();
  }

  /// Get a specific pass by ID
  Future<GatePassModel?> getGatePassById(String passId) async {
    final allPasses = await getAllPasses();
    try {
      return allPasses.firstWhere((pass) => pass.id == passId);
    } catch (e) {
      return null;
    }
  }

  /// Update pass status (for entry/exit scans)
  Future<bool> updatePassStatus(
    String passId,
    String status, {
    DateTime? enteredAt,
    DateTime? exitedAt,
  }) async {
    final passes = await getAllPasses();
    final index = passes.indexWhere((p) => p.id == passId);
    
    if (index == -1) return false;
    
    // Create updated pass
    final oldPass = passes[index];
    final updatedPass = GatePassModel(
      id: oldPass.id,
      shortId: oldPass.shortId,
      createdAt: oldPass.createdAt,
      student: oldPass.student,
      primaryVisitor: oldPass.primaryVisitor,
      additionalVisitors: oldPass.additionalVisitors,
      totalVisitors: oldPass.totalVisitors,
      reason: oldPass.reason,
      status: status,
      enteredAt: enteredAt ?? oldPass.enteredAt,
      exitedAt: exitedAt ?? oldPass.exitedAt,
      expiresAt: oldPass.expiresAt,
    );
    
    passes[index] = updatedPass;
    
    // Save back
    final prefs = await SharedPreferences.getInstance();
    final passesJson = passes.map((p) => p.toJson()).toList();
    await prefs.setString(_passesKey, jsonEncode(passesJson));
    
    return true;
  }

  /// Scan entry (updates status to 'entered')
  Future<Map<String, dynamic>> scanEntry(String passId) async {
    final pass = await getGatePassById(passId);
    
    if (pass == null) {
      return {'success': false, 'message': 'Pass not found'};
    }

    // Check expiry
    if (DateTime.now().isAfter(pass.expiresAt)) {
      await updatePassStatus(passId, 'expired');
      return {
        'success': false,
        'message': 'Pass has expired',
        'expiresAt': pass.expiresAt.toIso8601String(),
      };
    }

    // Check current status
    if (pass.status == 'entered') {
      return {
        'success': false,
        'message': 'Already entered. Use this pass to exit.',
        'enteredAt': pass.enteredAt?.toIso8601String(),
      };
    }

    if (pass.status == 'exited') {
      return {
        'success': false,
        'message': 'Pass already used (exited)',
        'exitedAt': pass.exitedAt?.toIso8601String(),
      };
    }

    // Update to entered
    final now = DateTime.now();
    final success = await updatePassStatus(
      passId,
      'entered',
      enteredAt: now,
    );

    if (success) {
      return {
        'success': true,
        'message': 'Entry granted',
        'status': 'entered',
        'enteredAt': now.toIso8601String(),
        'student': pass.student.name,
        'totalVisitors': pass.totalVisitors,
      };
    }

    return {'success': false, 'message': 'Failed to update entry'};
  }

  /// Scan exit (updates status to 'exited')
  Future<Map<String, dynamic>> scanExit(String passId) async {
    final pass = await getGatePassById(passId);
    
    if (pass == null) {
      return {'success': false, 'message': 'Pass not found'};
    }

    // Check expiry
    if (DateTime.now().isAfter(pass.expiresAt)) {
      await updatePassStatus(passId, 'expired');
      return {'success': false, 'message': 'Pass has expired'};
    }

    // Must be entered before exiting
    if (pass.status != 'entered') {
      return {
        'success': false,
        'message': 'Cannot exit - pass not used for entry',
        'currentStatus': pass.status,
      };
    }

    // Update to exited
    final now = DateTime.now();
    final success = await updatePassStatus(
      passId,
      'exited',
      exitedAt: now,
    );

    if (success) {
      return {
        'success': true,
        'message': 'Exit recorded',
        'status': 'exited',
        'exitedAt': now.toIso8601String(),
        'student': pass.student.name,
      };
    }

    return {'success': false, 'message': 'Failed to update exit'};
  }

  /// Delete a pass
  Future<bool> deletePass(String passId) async {
    final passes = await getAllPasses();
    passes.removeWhere((p) => p.id == passId);
    
    final prefs = await SharedPreferences.getInstance();
    final passesJson = passes.map((p) => p.toJson()).toList();
    await prefs.setString(_passesKey, jsonEncode(passesJson));
    
    return true;
  }

  /// Clear all passes (for testing)
  Future<void> clearAllPasses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_passesKey);
  }
}
