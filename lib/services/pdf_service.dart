import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PDFService {
  static Future<void> generateAndShareReport({
    required String date,
    required double moisture,
    required double ph,
    required String soilType,
    required double farmSize,
    required String crop,
    required String fertilizer,
    required String yieldEstimate,
    required String status,
    required String language,
  }) async {
    final pdf = pw.Document();

    final isLuganda = language == 'lg';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              isLuganda ? 'ALIPOOTI Y\'OKUKEBERA ETTAKA' : 'SOIL FERTILITY TEST REPORT',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green800,
              ),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.SizedBox(height: 20),

          // Farm Details
          pw.Header(level: 1, text: isLuganda ? 'EBIKWATA KU NNIMIRO' : 'FARM DETAILS'),
          pw.SizedBox(height: 10),
          _buildPDFRow(isLuganda ? 'Ennaku z\'Omwezi' : 'Date', date),
          _buildPDFRow(isLuganda ? 'Obunene bw\'Ennimiro' : 'Farm Size', '$farmSize ${isLuganda ? "eka" : "acres"}'),
          _buildPDFRow(isLuganda ? 'Ekika ky\'Ettaka' : 'Soil Type', soilType),
          pw.SizedBox(height: 20),

          // Soil Analysis
          pw.Header(level: 1, text: isLuganda ? 'EBYAFUNZE MU KUKEBERA' : 'SOIL ANALYSIS'),
          pw.SizedBox(height: 10),
          _buildPDFRow(isLuganda ? 'Amazzi mu Ttaka' : 'Moisture Content', '${moisture.toInt()}%'),
          _buildPDFRow(isLuganda ? 'Omuwendo gwa pH' : 'pH Level', ph.toStringAsFixed(1)),
          _buildPDFRow(isLuganda ? 'Embeera' : 'Status', status),
          pw.SizedBox(height: 20),

          // Recommendations
          pw.Header(level: 1, text: isLuganda ? 'EBIRIMEBWA' : 'RECOMMENDATIONS'),
          pw.SizedBox(height: 10),
          _buildPDFRow(isLuganda ? 'Ekirime' : 'Crop', crop),
          pw.SizedBox(height: 5),
          _buildPDFRow(isLuganda ? 'Ebigimusa' : 'Fertilizer', fertilizer),
          pw.SizedBox(height: 5),
          _buildPDFRow(isLuganda ? 'Ebirime by\'Osuubira' : 'Expected Yield', yieldEstimate),
          pw.SizedBox(height: 40),

          // Footer
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Text(
              isLuganda
                  ? 'Bamunanika Sub-County, Luwero District'
                  : 'Bamunanika Sub-County, Luwero District',
              style: pw.TextStyle(color: PdfColors.grey600, fontSize: 10),
            ),
          ),
          pw.Center(
            child: pw.Text(
              isLuganda
                  ? 'AI-Based Soil Fertility & Crop Advisor System'
                  : 'AI-Based Soil Fertility & Crop Advisor System',
              style: pw.TextStyle(color: PdfColors.grey600, fontSize: 10),
            ),
          ),
        ],
      ),
    );

    // Save and share
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/soil_report_$date.pdf');
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(file.path)],
      text: isLuganda ? 'Alipooti y\'Ettaka' : 'Soil Test Report',
    );
  }

  static pw.Widget _buildPDFRow(String label, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Expanded(
            flex: 2,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            flex: 3,
            child: pw.Text(value),
          ),
        ],
      ),
    );
  }
}