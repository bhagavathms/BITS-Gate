import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class QrPage extends StatelessWidget {
  final Map<String, dynamic> passData;
  const QrPage({super.key, required this.passData});

  // Create the JSON string that will be encoded in the QR
  String get _passJson => jsonEncode(passData);

  // Create PDF with QR and details, then open print/save dialog
  Future<void> _exportPdf(BuildContext context) async {
    final doc = pw.Document();
    final passJson = _passJson;
    final passengers = (passData['passengers'] as List<dynamic>?) ?? [];

    doc.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('BITS Car Entry Pass', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text('Pass ID: ${passData['id'] ?? ''}'),
              pw.SizedBox(height: 12),
              pw.Container(
                height: 200,
                width: 200,
                child: pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: passJson),
              ),
              pw.SizedBox(height: 12),
              pw.Text('Student: ${passData['student']?['name'] ?? ''}'),
              pw.Text('Roll: ${passData['student']?['roll'] ?? ''}'),
              pw.Text('Email: ${passData['student']?['email'] ?? ''}'),
              pw.SizedBox(height: 8),
              pw.Text('Passengers:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: passengers.map<pw.Widget>((p) {
                  final mp = Map<String, dynamic>.from(p);
                  return pw.Text('- ${mp['name']} (${mp['role']})');
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    // Use the printing package to open OS print/save dialog
    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    // UI uses same white gradient background; black text
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Colors.white, Color(0xFFF7F7F7)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('QR Pass', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // On-screen QR
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(
                    data: _passJson,
                    version: QrVersions.auto,
                    size: 240,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Pass ID: ${passData['id'] ?? ''}', style: const TextStyle(color: Colors.black)),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  ),
                  icon: const Icon(Icons.download),
                  label: const Text('Download'),
                  onPressed: () => _exportPdf(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
