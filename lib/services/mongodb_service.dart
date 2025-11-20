import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gate_pass_model.dart';

/// MongoDB Atlas Data API Service
/// 
/// Setup Instructions:
/// 1. Create MongoDB Atlas account at https://www.mongodb.com/cloud/atlas
/// 2. Create a cluster and database named 'bits_gate_db'
/// 3. Create collection named 'gate_passes'
/// 4. Enable Data API in Atlas
/// 5. Get your API URL and API Key
/// 6. Update the constants below
class MongoDBService {
  // TODO: Replace these with your actual MongoDB Atlas credentials
  // See MONGODB_SETUP.md for detailed setup instructions
  static const String _apiUrl = 'YOUR_MONGODB_DATA_API_URL';
  static const String _apiKey = 'YOUR_MONGODB_API_KEY';
  static const String _dataSource = 'YOUR_CLUSTER_NAME'; // e.g., 'Cluster0'
  static const String _database = 'bits_gate_db';
  static const String _collection = 'gate_passes';

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'api-key': _apiKey,
  };

  // Check if MongoDB is configured
  bool get isConfigured =>
      !_apiUrl.startsWith('YOUR_') &&
      !_apiKey.startsWith('YOUR_') &&
      !_dataSource.startsWith('YOUR_');

  void _validateConfiguration() {
    if (!isConfigured) {
      throw Exception(
        '⚠️ MongoDB not configured!\n\n'
        'Please set up MongoDB Atlas:\n'
        '1. Create account at https://www.mongodb.com/cloud/atlas\n'
        '2. Create a cluster and enable Data API\n'
        '3. Update credentials in:\n'
        '   lib/services/mongodb_service.dart\n\n'
        'See MONGODB_SETUP.md for detailed instructions.'
      );
    }
  }

  /// Save a new gate pass to MongoDB
  Future<Map<String, dynamic>> saveGatePass(GatePassModel gatePass) async {
    _validateConfiguration(); // Check if MongoDB is configured
    
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/action/insertOne'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'document': gatePass.toJson(),
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to save gate pass: ${response.body}');
      }
    } catch (e) {
      throw Exception('MongoDB Error: $e');
    }
  }

  /// Get all gate passes for a specific student email
  Future<List<GatePassModel>> getGatePassesByEmail(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/action/find'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {'student.email': email},
          'sort': {'createdAt': -1}, // Most recent first
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final documents = data['documents'] as List;
        return documents.map((doc) => GatePassModel.fromJson(doc)).toList();
      } else {
        throw Exception('Failed to fetch gate passes: ${response.body}');
      }
    } catch (e) {
      throw Exception('MongoDB Error: $e');
    }
  }

  /// Get a specific gate pass by ID
  Future<GatePassModel?> getGatePassById(String passId) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/action/findOne'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {'passId': passId},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['document'] != null) {
          return GatePassModel.fromJson(data['document']);
        }
        return null;
      } else {
        throw Exception('Failed to fetch gate pass: ${response.body}');
      }
    } catch (e) {
      throw Exception('MongoDB Error: $e');
    }
  }

  /// Update gate pass status (created, entered, exited, expired)
  Future<bool> updateGatePassStatus(String passId, String status) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/action/updateOne'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {'passId': passId},
          'update': {
            '\$set': {
              'status': status,
            }
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['modifiedCount'] == 1;
      } else {
        throw Exception('Failed to update status: ${response.body}');
      }
    } catch (e) {
      throw Exception('MongoDB Error: $e');
    }
  }

  /// Scan pass at entry gate - Updates status to 'entered' and sets enteredAt timestamp
  Future<Map<String, dynamic>> scanEntry(String passId) async {
    try {
      // First, get the current pass to check status and expiry
      final pass = await getGatePassById(passId);
      
      if (pass == null) {
        return {
          'success': false,
          'message': 'Pass not found',
        };
      }

      // Check if pass has expired (48 hours from creation)
      if (DateTime.now().isAfter(pass.expiresAt)) {
        // Update status to expired
        await updateGatePassStatus(passId, 'expired');
        return {
          'success': false,
          'message': 'Pass has expired',
          'expiresAt': pass.expiresAt.toIso8601String(),
        };
      }

      // Check if already entered
      if (pass.status == 'entered') {
        return {
          'success': false,
          'message': 'Already entered. Use this pass to exit.',
          'enteredAt': pass.enteredAt?.toIso8601String(),
        };
      }

      // Check if already exited
      if (pass.status == 'exited') {
        return {
          'success': false,
          'message': 'Pass already used (exited)',
          'exitedAt': pass.exitedAt?.toIso8601String(),
        };
      }

      // Update to entered status
      final response = await http.post(
        Uri.parse('$_apiUrl/action/updateOne'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {'passId': passId},
          'update': {
            '\$set': {
              'status': 'entered',
              'enteredAt': DateTime.now().toIso8601String(),
            }
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['modifiedCount'] == 1) {
          return {
            'success': true,
            'message': 'Entry granted',
            'status': 'entered',
            'enteredAt': DateTime.now().toIso8601String(),
            'student': pass.student.name,
            'totalVisitors': pass.totalVisitors,
          };
        }
      }
      
      return {
        'success': false,
        'message': 'Failed to update entry',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  /// Scan pass at exit gate - Updates status to 'exited' and sets exitedAt timestamp
  Future<Map<String, dynamic>> scanExit(String passId) async {
    try {
      // First, get the current pass to check status
      final pass = await getGatePassById(passId);
      
      if (pass == null) {
        return {
          'success': false,
          'message': 'Pass not found',
        };
      }

      // Check if pass has expired
      if (DateTime.now().isAfter(pass.expiresAt)) {
        await updateGatePassStatus(passId, 'expired');
        return {
          'success': false,
          'message': 'Pass has expired',
        };
      }

      // Must be entered before exiting
      if (pass.status != 'entered') {
        return {
          'success': false,
          'message': 'Cannot exit - pass not used for entry',
          'currentStatus': pass.status,
        };
      }

      // Check if already exited
      if (pass.status == 'exited') {
        return {
          'success': false,
          'message': 'Already exited',
          'exitedAt': pass.exitedAt?.toIso8601String(),
        };
      }

      // Update to exited status
      final response = await http.post(
        Uri.parse('$_apiUrl/action/updateOne'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {'passId': passId},
          'update': {
            '\$set': {
              'status': 'exited',
              'exitedAt': DateTime.now().toIso8601String(),
            }
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['modifiedCount'] == 1) {
          return {
            'success': true,
            'message': 'Exit recorded',
            'status': 'exited',
            'exitedAt': DateTime.now().toIso8601String(),
            'student': pass.student.name,
          };
        }
      }
      
      return {
        'success': false,
        'message': 'Failed to update exit',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  /// Check and expire old passes (those older than 48 hours)
  /// This should be called periodically or when fetching passes
  Future<int> expireOldPasses() async {
    try {
      final expiryTime = DateTime.now().subtract(const Duration(hours: 48));
      
      final response = await http.post(
        Uri.parse('$_apiUrl/action/updateMany'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {
            'createdAt': {'\$lt': expiryTime.toIso8601String()},
            'status': {'\$in': ['created', 'entered']}, // Don't update already exited/expired
          },
          'update': {
            '\$set': {
              'status': 'expired',
            }
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['modifiedCount'] ?? 0;
      }
      return 0;
    } catch (e) {
      print('Error expiring old passes: $e');
      return 0;
    }
  }

  /// Delete a gate pass
  Future<bool> deleteGatePass(String passId) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/action/deleteOne'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {'passId': passId},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['deletedCount'] == 1;
      } else {
        throw Exception('Failed to delete gate pass: ${response.body}');
      }
    } catch (e) {
      throw Exception('MongoDB Error: $e');
    }
  }

  /// Get all active/entered passes for a student (not exited or expired)
  Future<List<GatePassModel>> getActivePassesByEmail(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/action/find'),
        headers: _headers,
        body: jsonEncode({
          'dataSource': _dataSource,
          'database': _database,
          'collection': _collection,
          'filter': {
            'student.email': email,
            'status': {'\$in': ['created', 'entered']}, // Only active passes
          },
          'sort': {'createdAt': -1},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final documents = data['documents'] as List;
        return documents.map((doc) => GatePassModel.fromJson(doc)).toList();
      } else {
        throw Exception('Failed to fetch active passes: ${response.body}');
      }
    } catch (e) {
      throw Exception('MongoDB Error: $e');
    }
  }
}
