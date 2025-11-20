import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/student_provider.dart';
import '../models/gate_pass_model.dart';
import '../services/local_storage_service.dart';
import 'qr_page.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _storageService = LocalStorageService();
  List<GatePassModel> _passes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPasses();
  }

  Future<void> _loadPasses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final student = Provider.of<StudentProvider>(context, listen: false).student;
      if (student?.email != null) {
        final passes = await _storageService.getGatePassesByEmail(student!.email);
        setState(() {
          _passes = passes;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'No student email found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load passes: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
          title: Text('History',
              style: TextStyle(color: isDark ? Colors.white : Colors.black)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadPasses,
            ),
          ],
        ),
        body: _buildBody(isDark),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadPasses,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_passes.isEmpty) {
      return const Center(
        child: Text(
          'No passes generated yet.\nCreate your first pass!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPasses,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _passes.length,
        itemBuilder: (context, index) {
          final pass = _passes[index];
          return _buildPassCard(pass, isDark);
        },
      ),
    );
  }

  Widget _buildPassCard(GatePassModel pass, bool isDark) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
    
    // Determine status color and display text
    Color statusColor;
    String statusText;
    
    switch (pass.status) {
      case 'created':
        statusColor = Colors.blue;
        statusText = 'CREATED';
        break;
      case 'entered':
        statusColor = Colors.green;
        statusText = 'ENTERED';
        break;
      case 'exited':
        statusColor = Colors.orange;
        statusText = 'EXITED';
        break;
      case 'expired':
        statusColor = Colors.red;
        statusText = 'EXPIRED';
        break;
      default:
        statusColor = Colors.grey;
        statusText = pass.status.toUpperCase();
    }

    // Check if pass has expired
    final isExpired = DateTime.now().isAfter(pass.expiresAt);
    if (isExpired && pass.status != 'expired') {
      statusColor = Colors.red;
      statusText = 'EXPIRED';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pass.id,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      if (pass.shortId != null)
                        Text(
                          'ID: ${pass.shortId}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.calendar_today, 'Created: ${dateFormat.format(pass.createdAt)}', isDark),
            if (pass.enteredAt != null)
              _buildInfoRow(Icons.login, 'Entered: ${dateFormat.format(pass.enteredAt!)}', isDark, color: Colors.green),
            if (pass.exitedAt != null)
              _buildInfoRow(Icons.logout, 'Exited: ${dateFormat.format(pass.exitedAt!)}', isDark, color: Colors.orange),
            _buildInfoRow(
              Icons.timer_outlined, 
              'Expires: ${dateFormat.format(pass.expiresAt)}', 
              isDark,
              color: isExpired ? Colors.red : Colors.blue,
            ),
            const Divider(height: 20),
            _buildInfoRow(Icons.person, pass.primaryVisitor.name, isDark),
            _buildInfoRow(Icons.badge, pass.primaryVisitor.role, isDark),
            _buildInfoRow(Icons.people, '${pass.totalVisitors} visitor(s)', isDark),
            if (pass.additionalVisitors.isNotEmpty)
              _buildInfoRow(Icons.group, '+ ${pass.additionalVisitors.length} additional', isDark),
            const SizedBox(height: 8),
            Text(
              'Reason: ${pass.reason}',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            // View QR Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Convert pass model to passData map for QR page
                  final passData = {
                    'id': pass.id,
                    'shortId': pass.shortId,
                    'createdAt': pass.createdAt.toIso8601String(),
                    'student': {
                      'name': pass.student.name,
                      'roll': pass.student.rollNo,
                      'email': pass.student.email,
                    },
                    'visitor': {
                      'name': pass.primaryVisitor.name,
                      'role': pass.primaryVisitor.role,
                    },
                    'additionalVisitors': pass.additionalVisitors
                        .map((v) => {'name': v.name, 'role': v.role})
                        .toList(),
                    'totalVisitors': pass.totalVisitors,
                    'reason': pass.reason,
                    'status': pass.status,
                    'enteredAt': pass.enteredAt?.toIso8601String(),
                    'exitedAt': pass.exitedAt?.toIso8601String(),
                    'expiresAt': pass.expiresAt.toIso8601String(),
                  };
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QrPage(passData: passData),
                    ),
                  );
                },
                icon: const Icon(Icons.qr_code_2),
                label: const Text('View QR Code'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, bool isDark, {Color? color}) {
    final textColor = color ?? (isDark ? Colors.grey[300] : Colors.grey[800]);
    final iconColor = color ?? (isDark ? Colors.grey[400] : Colors.grey[600]);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: textColor,
                fontWeight: color != null ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
