import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'qr_page.dart';

class CreatePassScreen extends StatefulWidget {
  const CreatePassScreen({super.key});
  @override
  State<CreatePassScreen> createState() => _CreatePassScreenState();
}

class _CreatePassScreenState extends State<CreatePassScreen> {
  final TextEditingController _passengerNameController = TextEditingController();
  String? _selectedRole;
  final List<Map<String, String>> _passengers = [];

  // Example student info (placeholder). Later you can wire these with actual auth data.
  final String studentName = 'Your Name';
  final String rollNo = 'H20250167';
  final String studentEmail = 'h20250167@pilani.bits-pilani.ac.in';

  final _uuid = const Uuid();

  @override
  void dispose() {
    _passengerNameController.dispose();
    super.dispose();
  }

  void _addPassenger() {
    final name = _passengerNameController.text.trim();
    final role = _selectedRole;
    if (name.isEmpty || role == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter name and select role')));
      return;
    }
    setState(() {
      _passengers.add({'name': name, 'role': role});
      _passengerNameController.clear();
      _selectedRole = null;
    });
  }

  void _generateAndGoToQr() {
    // Build pass data map
    final passMap = {
      'id': 'PASS-${_uuid.v4()}',
      'createdAt': DateTime.now().toIso8601String(),
      'student': {
        'name': studentName,
        'roll': rollNo,
        'email': studentEmail,
      },
      'passengers': _passengers,
    };

    // Convert to JSON string for QR (done in QR page)
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QrPage(passData: passMap)),
    );
  }

  Widget _scaffoldWithGradient({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Color(0xFFF7F7F7)],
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
        appBar: AppBar(
          title: const Text('Create Pass', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Student info section (read-only display)
              const Text('Student Info', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 8),
              Text('Name: $studentName', style: const TextStyle(color: Colors.black)),
              Text('Roll No: $rollNo', style: const TextStyle(color: Colors.black)),
              Text('Email: $studentEmail', style: const TextStyle(color: Colors.black)),
              const SizedBox(height: 18),

              const Divider(),
              const SizedBox(height: 8),
              const Text('Add Passenger', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 8),

              TextField(
                controller: _passengerNameController,
                decoration: const InputDecoration(
                  labelText: 'Passenger name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(border: OutlineInputBorder()),
                value: _selectedRole,
                items: ['Student', 'Family', 'Driver', 'Other']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                hint: const Text('Select role'),
                onChanged: (v) => setState(() => _selectedRole = v),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                    onPressed: _addPassenger,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => setState(() => _passengers.clear()),
                    child: const Text('Clear All', style: TextStyle(color: Colors.black)),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Added passengers:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 8),
              ..._passengers.asMap().entries.map((e) {
                final idx = e.key;
                final p = e.value;
                return ListTile(
                  tileColor: Colors.white,
                  title: Text(p['name'] ?? '', style: const TextStyle(color: Colors.black)),
                  subtitle: Text(p['role'] ?? '', style: const TextStyle(color: Colors.black)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.black54),
                    onPressed: () => setState(() => _passengers.removeAt(idx)),
                  ),
                );
              }).toList(),

              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                  child: const Text('Generate Pass'),
                  onPressed: _passengers.isEmpty
                      ? null
                      : _generateAndGoToQr, // disable if no passengers
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
