import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

/// Demo Scanner Screen - Shows how security personnel would scan passes
/// In production, this would be a separate app with QR scanner
class ScannerDemoScreen extends StatefulWidget {
  const ScannerDemoScreen({super.key});

  @override
  State<ScannerDemoScreen> createState() => _ScannerDemoScreenState();
}

class _ScannerDemoScreenState extends State<ScannerDemoScreen> {
  final _passIdController = TextEditingController();
  final _storageService = LocalStorageService();
  bool _isLoading = false;
  Map<String, dynamic>? _scanResult;

  @override
  void dispose() {
    _passIdController.dispose();
    super.dispose();
  }

  Future<void> _scanEntry() async {
    final passId = _passIdController.text.trim();
    if (passId.isEmpty) {
      _showMessage('Enter Pass ID', Colors.orange);
      return;
    }

    setState(() {
      _isLoading = true;
      _scanResult = null;
    });

    try {
      final result = await _storageService.scanEntry(passId);
      setState(() {
        _scanResult = result;
        _isLoading = false;
      });

      if (result['success'] == true) {
        _showMessage(result['message'], Colors.green);
      } else {
        _showMessage(result['message'], Colors.red);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showMessage('Error: $e', Colors.red);
    }
  }

  Future<void> _scanExit() async {
    final passId = _passIdController.text.trim();
    if (passId.isEmpty) {
      _showMessage('Enter Pass ID', Colors.orange);
      return;
    }

    setState(() {
      _isLoading = true;
      _scanResult = null;
    });

    try {
      final result = await _storageService.scanExit(passId);
      setState(() {
        _scanResult = result;
        _isLoading = false;
      });

      if (result['success'] == true) {
        _showMessage(result['message'], Colors.green);
      } else {
        _showMessage(result['message'], Colors.red);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showMessage('Error: $e', Colors.red);
    }
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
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
          title: const Text('Security Scanner Demo'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info Card
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Scanner Demo',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This demonstrates how security personnel would scan QR codes at entry/exit gates. In production, this would be a separate app with camera scanning.',
                        style: TextStyle(color: Colors.blue.shade900, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Pass ID Input
              TextField(
                controller: _passIdController,
                decoration: InputDecoration(
                  labelText: 'Pass ID',
                  hintText: 'PASS-XXXXXXXX',
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.white,
                  prefixIcon: const Icon(Icons.qr_code_scanner),
                ),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 24),

              // Scan Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _scanEntry,
                      icon: const Icon(Icons.login),
                      label: const Text('SCAN ENTRY'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _scanExit,
                      icon: const Icon(Icons.logout),
                      label: const Text('SCAN EXIT'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),

              // Scan Result
              if (_scanResult != null) ...[
                const SizedBox(height: 24),
                Card(
                  color: _scanResult!['success'] == true
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _scanResult!['success'] == true
                                  ? Icons.check_circle
                                  : Icons.error,
                              color: _scanResult!['success'] == true
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _scanResult!['success'] == true
                                  ? 'Success'
                                  : 'Failed',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: _scanResult!['success'] == true
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._scanResult!.entries.map((entry) {
                          if (entry.key == 'success') return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 120,
                                  child: Text(
                                    '${entry.key}:',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.value.toString(),
                                    style: const TextStyle(),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Status Flow Info
              Card(
                color: isDark ? Colors.grey[850] : Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status Flow:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildStatusFlowItem('1', 'CREATED', 'Pass is generated', Colors.blue),
                      _buildStatusFlowItem('2', 'ENTERED', 'First scan at entry gate', Colors.green),
                      _buildStatusFlowItem('3', 'EXITED', 'Second scan at exit gate', Colors.orange),
                      _buildStatusFlowItem('4', 'EXPIRED', 'Auto after 48 hours', Colors.red),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFlowItem(String step, String status, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color, width: 2),
            ),
            child: Center(
              child: Text(
                step,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
