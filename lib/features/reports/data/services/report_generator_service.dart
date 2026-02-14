import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class ReportGeneratorService {
  Future<void> generateReport({
    required String userName,
    required String patientId,
    required DateTime startDate,
    required DateTime endDate,
    required double avgGlucose,
    required double tirPercent,
    required int hyperEvents,
    required int hypoEvents,
  }) async {
    final pdf = pw.Document();

    final font = await PdfGoogleFonts.openSansRegular();
    final fontBold = await PdfGoogleFonts.openSansBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (context) => [
          _buildHeader(userName, patientId, startDate, endDate),
          pw.Divider(color: PdfColors.blue200),
          _buildSummarySection(avgGlucose, tirPercent, hyperEvents, hypoEvents),
          pw.Divider(color: PdfColors.blue200),
          _buildChartSection(), // Uses internal dummy data as requested
          pw.SizedBox(height: 20),
          _buildMealTable(), // Uses internal dummy data as requested
          pw.Divider(color: PdfColors.blue200),
          _buildFooter(),
        ],
      ),
    );

    try {
      // Save and share
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename:
            'glucopatch_report_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf',
      );
    } catch (e) {
      print('Error sharing PDF: $e');
      // In a real app, we might show a fallback UI or log this
    }
  }

  pw.Widget _buildHeader(String name, String id, DateTime start, DateTime end) {
    final formatter = DateFormat('MMM d, yyyy');
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'GlucoPatch™ Clinical Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Generated: ${formatter.format(DateTime.now())}',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey,
                  ),
                ),
                pw.Text(
                  'ID: $id',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'PATIENT',
                  style: const pw.TextStyle(color: PdfColors.grey),
                ),
                pw.Text(
                  name,
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'REPORT PERIOD',
                  style: const pw.TextStyle(color: PdfColors.grey),
                ),
                pw.Text(
                  '${formatter.format(start)} - ${formatter.format(end)}',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildSummarySection(double avg, double tir, int hyper, int hypo) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Header(level: 1, text: 'SUMMARY METRICS'),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildMetricCard('Avg Glucose', '${avg.toInt()} mg/dL'),
            _buildMetricCard('Time in Range', '${tir.toInt()}%'),
            _buildMetricCard(
              'Hyperglycemic',
              '$hyper events',
              color: PdfColors.orange,
            ),
            _buildMetricCard(
              'Hypoglycemic',
              '$hypo events',
              color: PdfColors.red,
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildMetricCard(
    String title,
    String value, {
    PdfColor color = PdfColors.black,
  }) {
    return pw.Container(
      width: 110,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue200),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColors.white,
      ),
      child: pw.Column(
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildChartSection() {
    // Dummy Data: 30 days of data, stable with one spike
    final data = <pw.PointChartValue>[];
    for (int i = 0; i < 30; i++) {
      double val = 120 + (i % 5) * 5.0; // Base oscillation
      if (i == 15) val = 190; // The "minor post-meal spike"
      data.add(pw.PointChartValue(i.toDouble(), val));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Header(level: 1, text: 'GLUCOSE TRENDS (30 DAYS)'),
        pw.SizedBox(height: 20),
        pw.Container(
          height: 160,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.blue200),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Chart(
            grid: pw.CartesianGrid(
              xAxis: pw.FixedAxis([
                0,
                10,
                20,
                30,
              ], format: (v) => '${v.toInt()}d'),
              yAxis: pw.FixedAxis([70, 120, 180, 250]),
            ),
            datasets: [
              pw.LineDataSet(
                drawSurface: true,
                isCurved: true,
                drawPoints: false,
                color: PdfColors.blue,
                data: data,
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildMealTable() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Header(level: 1, text: 'MEAL IMPACT ANALYSIS'),
        pw.SizedBox(height: 10),
        pw.Table.fromTextArray(
          headers: ['Meal Type', 'Food Item', 'Glucose Impact', 'Status'],
          data: [
            ['Breakfast', 'Oats', '+15 mg/dL', 'Stable'],
            ['Lunch', 'Biryani', '+42 mg/dL', 'Spike Alert'],
            ['Dinner', 'Salad', '+8 mg/dL', 'Excellent'],
          ],
          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
          rowDecoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: PdfColors.blue200)),
          ),
          cellAlignment: pw.Alignment.centerLeft,
          cellAlignments: {2: pw.Alignment.centerRight},
        ),
        pw.SizedBox(height: 10),
        pw.Divider(color: PdfColors.blue200),
      ],
    );
  }

  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.SizedBox(height: 30),
        pw.Text(
          'Values are for informational purposes. Please correlate with clinical findings before making medication changes.',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'GlucoPatch™ Report • Generated on ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }
}
