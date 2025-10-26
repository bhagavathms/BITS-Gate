import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'qr_page.dart';

class CreatePassScreen extends StatefulWidget {
  const CreatePassScreen({super.key});
  @override
  State<CreatePassScreen> createState() => _CreatePassScreenState();
}

class _CreatePassScreenState extends State<CreatePassScreen> {
  final TextEditingController _passengerNameController =
      TextEditingController();
  String? _selectedRole;
  final List<Map<String, String>> _passengers = [];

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter name and select role')),
      );
      return;
    }
    setState(() {
      _passengers.add({'name': name, 'role': role});
      _passengerNameController.clear();
      _selectedRole = null;
    });
  }

  void _generateAndGoToQr(User user) {
    final passMap = {
      'id': 'PASS-${_uuid.v4()}',
      'createdAt': DateTime.now().toIso8601String(),
      'student': {
        'name': user.displayName ?? 'Unknown',
        'email': user.email ?? 'No email',
        'photoUrl': user.photoURL ?? '',
        'uid': user.uid,
      },
      'passengers': _passengers,
    };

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
    final user = FirebaseAuth.instance.currentUser;

    return _scaffoldWithGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Create Pass',
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: user == null
            ? const Center(
                child: Text(
                  'No user signed in',
                  style: TextStyle(color: Colors.black),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 👤 Student info section
                    const Text(
                      'Student Info',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Profile picture + name + email
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ✅ Circular avatar
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: user.photoURL != null
                              ? NetworkImage(user.photoURL!)
                              : null,
                          child: user.photoURL == null
                              ? const Icon(
                                  Icons.person,
                                  color: Colors.black54,
                                  size: 35,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),

                        // Name + Email text
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName ?? 'No Name',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email ?? 'No Email',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 8),

                    // 🚖 Passenger section
                    const Text(
                      'Add Passenger',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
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
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedRole,
                      items: ['Student', 'Family', 'Driver', 'Other']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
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
                          child: const Text(
                            'Clear All',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Added passengers:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // List of passengers
                    ..._passengers.asMap().entries.map((e) {
                      final idx = e.key;
                      final p = e.value;
                      return ListTile(
                        tileColor: Colors.white,
                        title: Text(
                          p['name'] ?? '',
                          style: const TextStyle(color: Colors.black),
                        ),
                        subtitle: Text(
                          p['role'] ?? '',
                          style: const TextStyle(color: Colors.black),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.black54),
                          onPressed: () =>
                              setState(() => _passengers.removeAt(idx)),
                        ),
                      );
                    }),

                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                        onPressed: _passengers.isEmpty
                            ? null
                            : () => _generateAndGoToQr(user),
                        child: const Text('Generate Pass'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
