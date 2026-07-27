import 'package:kiosk_core/kiosk_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// One test's metrics within a session (null [metrics] = not completed / no data).
typedef SessionTestMetrics = ({String testId, Map<String, dynamic>? metrics});

/// Builds a PDF report for an entire kiosk session (all configured tests).
Future<pw.Document> buildFullSessionMetricsPdf({
  required Participant participant,
  required Physician physician,
  required List<SessionTestMetrics> tests,
  required Map<String, bool> metricVisibility,
  String sessionLabel = '',
  String sessionNote = '',
  DateTime? sessionStartedAt,
}) async {
  final pdf = pw.Document();
  final generatedAt = DateTime.now();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) {
        final widgets = <pw.Widget>[
          pw.Header(
            level: 0,
            child: pw.Text(
              'Kiosk session report',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 8),
          _infoLine('Participant', participant.label),
          _infoLine(
            'Phone',
            participant.phone.isNotEmpty ? participant.phone : participant.id,
          ),
          _infoLine('Clinician', physician.displayName),
          if (sessionLabel.isNotEmpty) _infoLine('Session', sessionLabel),
          if (sessionStartedAt != null)
            _infoLine('Date', _formatDate(sessionStartedAt)),
          if (sessionNote.trim().isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'Session note',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(sessionNote.trim()),
          ],
        ];

        if (tests.isEmpty) {
          widgets.addAll([
            pw.SizedBox(height: 20),
            pw.Text('No tests were configured for this session.'),
          ]);
        }

        for (final test in tests) {
          widgets.addAll(
            _buildTestSection(
              testId: test.testId,
              rawMetrics: test.metrics,
              metricVisibility: metricVisibility,
            ),
          );
        }

        widgets.addAll([
          pw.SizedBox(height: 24),
          pw.Text(
            'This report is a measurement aid and does not constitute a diagnosis.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Generated ${_formatDateTime(generatedAt)}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ]);

        return widgets;
      },
    ),
  );

  return pdf;
}

List<pw.Widget> _buildTestSection({
  required String testId,
  required Map<String, dynamic>? rawMetrics,
  required Map<String, bool> metricVisibility,
}) {
  final testName = TestIds.displayName(testId);
  final section = <pw.Widget>[
    pw.SizedBox(height: 20),
    pw.Text(
      testName,
      style: pw.TextStyle(
        fontSize: 14,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
    pw.SizedBox(height: 8),
  ];

  if (rawMetrics == null || rawMetrics.isEmpty) {
    section.add(
      pw.Text(
        'No results recorded for this test.',
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
      ),
    );
    return section;
  }

  final rows = MetricRegistry.visibleMetricRows(
    testId: testId,
    rawMetrics: rawMetrics,
    metricVisibility: metricVisibility,
  );

  if (rows.isEmpty) {
    section.add(
      pw.Text(
        'No visible metrics for this test.',
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
      ),
    );
    return section;
  }

  section.add(
    pw.TableHelper.fromTextArray(
      headers: ['Metric', 'Value'],
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
      },
      data: rows.map((r) => [r.key, r.value]).toList(),
      cellStyle: const pw.TextStyle(fontSize: 10),
      headerStyle: pw.TextStyle(
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );

  return section;
}

pw.Widget _infoLine(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.TextSpan(text: value),
        ],
      ),
    ),
  );
}

String _formatDate(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String _formatDateTime(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final min = dt.minute.toString().padLeft(2, '0');
  return '${_formatDate(dt)} $h:$min';
}

/// Safe filename for a full session export.
String sessionMetricsPdfFilename({
  required Participant participant,
  String sessionLabel = '',
}) {
  final phone =
      participant.phone.isNotEmpty ? participant.phone : participant.id;
  final sessionPart = sessionLabel.isEmpty
      ? 'session'
      : sessionLabel.toLowerCase().replaceAll(' ', '-');
  return '${phone}_$sessionPart.pdf';
}
