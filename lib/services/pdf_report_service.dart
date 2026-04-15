import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/medication.dart';
import '../models/health_metric.dart';
import '../models/symptom_entry.dart';
import '../models/user_profile.dart';

class PdfReportService {
  static const _green = PdfColor.fromInt(0xFF369C62);
  static const _darkText = PdfColor.fromInt(0xFF1A1A2E);
  static const _grayText = PdfColor.fromInt(0xFF6B7280);

  Future<void> generateAndShare({
    required UserProfile? profile,
    required List<Medication> meds,
    required List<HealthMetric> metrics,
    required List<SymptomEntry> symptoms,
    int days = 30,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));
    final dateFormat = DateFormat('yyyy-MM-dd');
    final dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm');

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      header: (context) => _buildHeader(profile, days),
      footer: (context) => _buildFooter(context),
      build: (context) => [
        // Patient info
        if (profile != null) ...[
          _sectionTitle('Patient Information'),
          _infoRow('Name', profile.name),
          if (profile.age != null) _infoRow('Age', '${profile.age}'),
          if (profile.gender != null) _infoRow('Gender', profile.gender!),
          if (profile.bloodType != null) _infoRow('Blood Type', profile.bloodType!),
          if (profile.diagnoses != null) _infoRow('Diagnoses', profile.diagnoses!),
          if (profile.allergies != null) _infoRow('Allergies', profile.allergies!),
          pw.SizedBox(height: 16),
        ],

        // Medications
        _sectionTitle('Medications (${meds.length})'),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(2),
            3: const pw.FlexColumnWidth(1.5),
            4: const pw.FlexColumnWidth(1.5),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8F5ED)),
              children: ['Medication', 'Dosage', 'Schedule', 'Adherence', 'Streak']
                .map((h) => _tableHeader(h)).toList(),
            ),
            ...meds.map((m) => pw.TableRow(children: [
              _tableCell(m.name),
              _tableCell(m.dosage),
              _tableCell(m.schedule),
              _tableCell('${(m.adherenceForDays(days) * 100).toStringAsFixed(0)}%'),
              _tableCell('${m.currentStreak}d'),
            ])),
          ],
        ),
        pw.SizedBox(height: 16),

        // Health metrics
        _sectionTitle('Health Metrics'),
        if (metrics.where((m) => m.date.isAfter(cutoff)).isEmpty)
          pw.Text('No metrics recorded in this period.',
            style: pw.TextStyle(color: _grayText, fontSize: 10))
        else
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(3),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8F5ED)),
                children: ['Date', 'Type', 'Value', 'Notes']
                  .map((h) => _tableHeader(h)).toList(),
              ),
              ...metrics.where((m) => m.date.isAfter(cutoff)).take(50).map((m) =>
                pw.TableRow(children: [
                  _tableCell(dateTimeFormat.format(m.date)),
                  _tableCell(m.displayType),
                  _tableCell(m.displayValue),
                  _tableCell(m.notes ?? ''),
                ])),
            ],
          ),
        pw.SizedBox(height: 16),

        // Symptoms
        _sectionTitle('Symptom Journal'),
        if (symptoms.where((s) => s.date.isAfter(cutoff)).isEmpty)
          pw.Text('No symptom entries in this period.',
            style: pw.TextStyle(color: _grayText, fontSize: 10))
        else
          ...symptoms.where((s) => s.date.isAfter(cutoff)).take(30).map((s) =>
            pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 6),
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                  pw.Text(dateFormat.format(s.date),
                    style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Mood: ${SymptomEntry.moodLabels[s.mood - 1]}',
                    style: const pw.TextStyle(fontSize: 10)),
                ]),
                if (s.symptoms.isNotEmpty)
                  pw.Text('Symptoms: ${s.symptoms.join(", ")}',
                    style: const pw.TextStyle(fontSize: 9, color: _grayText)),
                if (s.painLevel != null)
                  pw.Text('Pain level: ${s.painLevel}/10',
                    style: const pw.TextStyle(fontSize: 9, color: _grayText)),
                if (s.notes != null && s.notes!.isNotEmpty)
                  pw.Text('Notes: ${s.notes}',
                    style: const pw.TextStyle(fontSize: 9, color: _grayText)),
              ]),
            ),
          ),

        pw.SizedBox(height: 24),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: const PdfColor.fromInt(0xFFFFF3CD),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            'This report is generated automatically by Chronic Care Tracker app and is intended '
            'for informational purposes only. Always consult your healthcare provider.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColor.fromInt(0xFF856404)),
          ),
        ),
      ],
    ));

    await Printing.sharePdf(bytes: await pdf.save(),
      filename: 'health_report_${dateFormat.format(now)}.pdf');
  }

  static pw.Widget _buildHeader(UserProfile? profile, int days) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 16),
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _green, width: 2))),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Health Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: _green)),
          pw.Text('Chronic Care Tracker',
            style: const pw.TextStyle(fontSize: 10, color: _grayText)),
        ]),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Text('Period: Last $days days',
            style: const pw.TextStyle(fontSize: 10, color: _grayText)),
          pw.Text('Generated: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 10, color: _grayText)),
        ]),
      ]),
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Text('Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 9, color: _grayText)),
    );
  }

  static pw.Widget _sectionTitle(String title) => pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 8, top: 4),
    child: pw.Text(title,
      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _green)),
  );

  static pw.Widget _infoRow(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(children: [
      pw.SizedBox(width: 100,
        child: pw.Text('$label:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
      pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
    ]),
  );

  static pw.Widget _tableHeader(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(text,
      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _darkText)),
  );

  static pw.Widget _tableCell(String text) => pw.Padding(
    padding: const pw.EdgeInsets.all(6),
    child: pw.Text(text, style: const pw.TextStyle(fontSize: 9)),
  );
}
