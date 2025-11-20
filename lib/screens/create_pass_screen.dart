import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';

import '../providers/student_provider.dart';
import '../models/gate_pass_model.dart';
import '../services/local_storage_service.dart';
import 'qr_page.dart';

class CreatePassScreen extends StatefulWidget {
  const CreatePassScreen({super.key});

  @override
  State<CreatePassScreen> createState() => _CreatePassScreenState();
}

class _CreatePassScreenState extends State<CreatePassScreen> {
  final TextEditingController _visitorNameController = TextEditingController();
  final TextEditingController _totalVisitorsController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String? _selectedRole;
  final List<Map<String, String>> _additionalVisitors = [];

  final _uuid = const Uuid();
  final _storageService = LocalStorageService();
  bool _isLoading = false;

  @override
  void dispose() {
    _visitorNameController.dispose();
    _totalVisitorsController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _addExtraVisitor() {
    final name = _visitorNameController.text.trim();
    final role = _selectedRole;
    if (name.isEmpty || role == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter visitor name and select role')),
      );
      return;
    }
    setState(() {
      _additionalVisitors.add({'name': name, 'role': role});
      _visitorNameController.clear();
      _selectedRole = null;
    });
  }

  void _generatePass(StudentModel? student) async {
    print('🔍 _generatePass called with student: ${student?.name}, ${student?.rollNo}, ${student?.email}');
    
    final totalVisitorsText = _totalVisitorsController.text.trim();
    final reason = _reasonController.text.trim();
    final firstVisitorName = _additionalVisitors.isEmpty
        ? _visitorNameController.text.trim()
        : _additionalVisitors.first['name'];
    final firstVisitorRole = _additionalVisitors.isEmpty
        ? _selectedRole
        : _additionalVisitors.first['role'];

    if (firstVisitorName == null || firstVisitorName.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter at least one visitor name')));
      return;
    }
    if (firstVisitorRole == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select visitor role')));
      return;
    }
    if (totalVisitorsText.isEmpty || reason.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter total visitors and reason')));
      return;
    }

    // Validate total visitors is a number
    final totalVisitors = int.tryParse(totalVisitorsText);
    if (totalVisitors == null || totalVisitors < 1) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid number for total visitors')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uuid = _uuid.v4();
      final passId = 'PASS-${uuid.substring(0, 13).toUpperCase()}';
      final shortId = uuid.substring(0, 6).toUpperCase();
      final now = DateTime.now();
      
      // Create GatePassModel for MongoDB
      final gatePass = GatePassModel(
        id: passId,
        shortId: shortId,
        createdAt: now,
        student: StudentInfo(
          name: student?.name ?? 'No Name',
          rollNo: student?.rollNo ?? 'N/A',
          email: student?.email ?? 'No Email',
        ),
        primaryVisitor: VisitorInfo(
          name: firstVisitorName,
          role: firstVisitorRole,
        ),
        additionalVisitors: _additionalVisitors
            .map((v) => AdditionalVisitor(
                  name: v['name']!,
                  role: v['role']!,
                ))
            .toList(),
        totalVisitors: totalVisitors,
        reason: reason,
      );

      // Save to Local Storage
      await _storageService.saveGatePass(gatePass);

      // Create passMap for QR display
      final passMap = {
        'id': passId,
        'shortId': shortId,
        'createdAt': gatePass.createdAt.toIso8601String(),
        'student': {
          'name': gatePass.student.name,
          'roll': gatePass.student.rollNo,
          'email': gatePass.student.email,
        },
        'visitor': {
          'name': gatePass.primaryVisitor.name,
          'role': gatePass.primaryVisitor.role,
        },
        'additionalVisitors': _additionalVisitors,
        'totalVisitors': totalVisitors,
        'reason': gatePass.reason,
        'status': gatePass.status,
        'expiresAt': gatePass.expiresAt.toIso8601String(),
      };

      setState(() => _isLoading = false);

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Pass saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => QrPage(passData: passMap)),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save pass: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final student = Provider.of<StudentProvider>(context).student;
    
    print('🔍 CreatePassScreen build - student: ${student?.name}, ${student?.rollNo}, ${student?.email}');

    final textColor = isDark ? Colors.white : Colors.black;
    final boxColor = isDark ? Colors.white : Colors.grey.shade100;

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
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Create Pass', style: TextStyle(color: textColor)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Student Info',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 16)),
              const SizedBox(height: 8),
              Text('Name: ${student?.name ?? 'No Name'}',
                  style: TextStyle(color: textColor)),
              Text('Roll No: ${student?.rollNo ?? 'N/A'}',
                  style: TextStyle(color: textColor)),
              Text('Email: ${student?.email ?? 'No Email'}',
                  style: TextStyle(color: textColor)),
              const SizedBox(height: 18),

              Divider(color: isDark ? Colors.white24 : Colors.black12),
              const SizedBox(height: 12),

              Text('Pass Details',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: textColor, fontSize: 16)),

              const SizedBox(height: 10),
              _buildTextBox(
                controller: _totalVisitorsController,
                label: 'Total number of visitors',
                boxColor: boxColor,
                textColor: Colors.black,
              ),
              const SizedBox(height: 10),
              _buildTextBox(
                controller: _reasonController,
                label: 'Reason for visit',
                maxLines: 2,
                boxColor: boxColor,
                textColor: Colors.black,
              ),
              const SizedBox(height: 20),

              Text('Primary Visitor (mandatory)',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: textColor, fontSize: 16)),
              const SizedBox(height: 8),

              _buildTextBox(
                controller: _visitorNameController,
                label: 'Visitor name',
                boxColor: boxColor,
                textColor: Colors.black,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  filled: true,
                  fillColor: boxColor,
                  border: const OutlineInputBorder(),
                ),
                dropdownColor: boxColor,
                value: _selectedRole,
                items: ['Student', 'Family', 'Driver', 'Other']
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e, style: const TextStyle(color: Colors.black)),
                        ))
                    .toList(),
                hint: const Text('Select role', style: TextStyle(color: Colors.black)),
                onChanged: (v) => setState(() => _selectedRole = v),
              ),
              const SizedBox(height: 14),

              Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add More Visitors (optional)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                  onPressed: _addExtraVisitor,
                ),
              ),
              const SizedBox(height: 20),

              if (_additionalVisitors.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Additional Visitors:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor, fontSize: 16)),
                    const SizedBox(height: 8),
                    ..._additionalVisitors.asMap().entries.map((e) {
                      final idx = e.key;
                      final p = e.value;
                      return Card(
                        color: isDark ? Colors.grey[850] : Colors.white,
                        child: ListTile(
                          title: Text(p['name'] ?? '', style: TextStyle(color: textColor)),
                          subtitle: Text(p['role'] ?? '',
                              style: TextStyle(color: textColor.withOpacity(0.7))),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: textColor),
                            onPressed: () =>
                                setState(() => _additionalVisitors.removeAt(idx)),
                          ),
                        ),
                      );
                    }),
                  ],
                ),

              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                  onPressed: _isLoading ? null : () => _generatePass(student),
                  child: _isLoading 
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Generate Pass'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextBox({
    required TextEditingController controller,
    required String label,
    Color boxColor = Colors.white,
    Color textColor = Colors.black,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        filled: true,
        fillColor: boxColor,
        labelText: label,
        labelStyle: TextStyle(color: textColor.withOpacity(0.7)),
        border: const OutlineInputBorder(),
      ),
      style: TextStyle(color: textColor),
    );
  }
}
