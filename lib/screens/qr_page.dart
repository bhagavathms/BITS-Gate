import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../providers/student_provider.dart';

class QrPage extends StatelessWidget {
  final Map<String, dynamic> passData;
  const QrPage({super.key, required this.passData});

  String get _passJson => jsonEncode(passData);

  Future<Uint8List> _loadAssetImage(String path) async {
    final data = await rootBundle.load(path);
    return data.buffer.asUint8List();
  }

  /// ✅ Export PDF, Save Locally + Share
  Future<void> _exportPdf(BuildContext context) async {
    try {
      final student = Provider.of<StudentProvider>(context, listen: false).student;
      final doc = pw.Document();
      final shortId = passData['shortId'] ?? const Uuid().v4().substring(0, 6).toUpperCase();
      final imageBytes = await _loadAssetImage('assets/clock_tower.jpeg');

      final passJson = jsonEncode(passData);
      final totalVisitors = passData['totalVisitors']?.toString() ?? '';
      final reason = passData['reason'] ?? '';
      final rollNo = student?.rollNo ?? 'N/A';
      final name = student?.name ?? 'Student';
      final email = student?.email ?? 'No Email';

      // 🧾 Build PDF Layout
      doc.addPage(
        pw.Page(
          margin: const pw.EdgeInsets.all(24),
          build: (ctx) => pw.Center(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.ClipRRect(
                  horizontalRadius: 12,
                  verticalRadius: 12,
                  child: pw.Image(pw.MemoryImage(imageBytes),
                      width: 100, height: 100, fit: pw.BoxFit.cover),
                ),
                pw.SizedBox(height: 18),
                pw.Text("BITS GATE PASS",
                    style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800)),
                pw.SizedBox(height: 10),

                // Student Info
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey200,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Name: $name'),
                      pw.Text('Roll No: $rollNo'),
                      pw.Text('Email: $email'),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // QR Code
                pw.Container(
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(10),
                    boxShadow: [
                      pw.BoxShadow(
                          color: PdfColors.grey400,
                          blurRadius: 4,
                          spreadRadius: 1)
                    ],
                  ),
                  padding: const pw.EdgeInsets.all(16),
                  child: pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: passJson,
                    width: 180,
                    height: 180,
                  ),
                ),
                pw.SizedBox(height: 16),

                // Pass Details
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey200,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Total Visitors: $totalVisitors'),
                      pw.Text('Reason: $reason'),
                      pw.Text('Pass ID: $shortId',
                          style: pw.TextStyle(color: PdfColors.grey600)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  "Please present this QR code at the main gate.\n"
                  "This is an official digital entry pass issued by BITS Pilani.",
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                ),
              ],
            ),
          ),
        ),
      );

      // Generate PDF bytes
      final bytes = await doc.save();

      // On iOS, use Printing.sharePdf to open share sheet
      // On Android, it will also work to share/save
      if (!context.mounted) return;
      
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'BITS_GatePass_${rollNo}_$shortId.pdf',
      );

      // Show confirmation
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ PDF ready to save/share'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error creating PDF: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context).student;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = isDark ? Colors.white : Colors.black;
    final boxColor = isDark ? Colors.white : Colors.grey.shade100;

    final totalVisitors = passData['totalVisitors'] ?? '';
    final reason = passData['reason'] ?? '';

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
          title: Text('Digital Pass', style: TextStyle(color: textColor)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Clock Tower Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/clock_tower.jpeg',
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Student Info
                  _buildInfoBox(
                    title: 'Student Info',
                    content: [
                      'Name: ${student?.name ?? 'No Name'}',
                      'Roll No: ${student?.rollNo ?? 'N/A'}',
                      'Email: ${student?.email ?? 'No Email'}',
                    ],
                    boxColor: boxColor,
                    textColor: textColor,
                  ),
                  const SizedBox(height: 24),

                  // QR Display
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.white10
                              : Colors.black12.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: QrImageView(
                      data: _passJson,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Pass Details
                  _buildInfoBox(
                    title: 'Pass Details',
                    content: [
                      'Total Visitors: $totalVisitors',
                      'Reason: $reason',
                    ],
                    boxColor: boxColor,
                    textColor: textColor,
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Please show this QR code at the main gate.\n'
                    'This is an official digital entry pass issued by BITS Pilani.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textColor.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 24),

                  // ✅ Button renamed
                  ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Save & Share Pass (PDF)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _exportPdf(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBox({
    required String title,
    required List<String> content,
    required Color boxColor,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor)),
          const SizedBox(height: 8),
          for (final line in content)
            Text(line, style: const TextStyle(color: Colors.black, fontSize: 14)),
        ],
      ),
    );
  }
}
