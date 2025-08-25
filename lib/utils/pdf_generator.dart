import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/school.dart';
import '../models/lesson.dart';

/// Controls how the header/metadata section is rendered.
/// (You can add more styles later.)
enum PdfHeaderStyle { singleColumnKeyValue, tableHeader }

class PdfGenerator {
  PdfGenerator._();

  static Future<pw.Document> generateMonthlyWorkOrders({
    required String enterpriseName,
    required String instructorName,
    required String monthLabel,
    required int year,
    required List<School> schools,
    required Map<String, List<Lesson>> lessonsBySchool,
    PdfHeaderStyle headerStyle = PdfHeaderStyle.singleColumnKeyValue,
  }) async {
    final pdf = pw.Document();
    final titleStyle =
    pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800);
    final subtitleStyle =
    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold);

    bool addedAnyPage = false;

    for (final s in schools) {
      final lessons = (lessonsBySchool[s.id] ?? const <Lesson>[])
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      if (lessons.isEmpty) continue;

      addedAnyPage = true;

      final totalHours =
      lessons.fold<double>(0, (sum, l) => sum + (l.hours));

      pdf.addPage(
        pw.MultiPage(
          margin: const pw.EdgeInsets.all(28),
          build: (ctx) => [
            // Header
            pw.Text(enterpriseName, style: titleStyle),
            pw.SizedBox(height: 4),
            pw.Text('Instructors Work Order', style: subtitleStyle),
            pw.SizedBox(height: 12),

            // Info grid (Name / School / Activity / Month Year)
            _infoGrid(
              instructor: instructorName,
              school: s.name,
              activity: s.activity,
              monthAndYear: '$monthLabel $year',
              style: headerStyle,
            ),
            pw.SizedBox(height: 12),

            // Lessons table
            _buildLessonsTable(lessons),

            pw.SizedBox(height: 12),

            // Total hours box (right aligned)
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Container(
                padding:
                const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey700, width: 1),
                ),
                child: pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text('Total Hours',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(width: 8),
                    pw.Text(totalHours.toStringAsFixed(2)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Edge case: no schools had lessons this month
    if (!addedAnyPage) {
      pdf.addPage(
        pw.Page(
          build: (_) => pw.Center(
            child: pw.Text(
              'No lessons found for $monthLabel $year',
              style: const pw.TextStyle(fontSize: 18),
            ),
          ),
        ),
      );
    }

    return pdf;
  }

  // ========== Widgets / helpers ==========

  static pw.Widget _infoGrid({
    required String instructor,
    required String school,
    required String activity,
    required String monthAndYear,
    required PdfHeaderStyle style,
  }) {
    // Current style draws a compact 2x2 key/value table
    final key = pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold);
    final val = const pw.TextStyle(fontSize: 12);

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey600, width: 1),
      columnWidths: const {
        0: pw.FlexColumnWidth(1),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(1),
        3: pw.FlexColumnWidth(3),
      },
      children: [
        pw.TableRow(
          children: [
            _cell('Name:', style: key),
            _cell(instructor, style: val),
            _cell('School:', style: key),
            _cell(school, style: val),
          ],
        ),
        pw.TableRow(
          children: [
            _cell('Activity:', style: key),
            _cell(activity, style: val),
            _cell('Month:', style: key),
            _cell(monthAndYear, style: val),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildLessonsTable(List<Lesson> lessons) {
    final headerStyle =
    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12);

    final headers = const [
      'Date',
      'Description of Lesson Conducted',
      'Time In',
      'Time Out',
      'No. of Hrs.',
    ];

    final data = [
      for (final l in lessons) [
        DateFormat('d/M/yy').format(l.date),
        l.description,
        _fmtHHmm(l.timeIn),
        _fmtHHmm(l.timeOut),
        l.hours.toStringAsFixed(2),
      ],
    ];

    return pw.Table.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: headerStyle,
      headerDecoration:
      const pw.BoxDecoration(color: PdfColors.grey300),
      border: pw.TableBorder.all(color: PdfColors.grey600, width: 1),
      cellStyle: const pw.TextStyle(fontSize: 11),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.centerRight,
      },
      columnWidths: const {
        0: pw.FlexColumnWidth(1.2),
        1: pw.FlexColumnWidth(4),
        2: pw.FlexColumnWidth(1.2),
        3: pw.FlexColumnWidth(1.2),
        4: pw.FlexColumnWidth(1.2),
      },
    );
  }

  static pw.Widget _cell(String text, {pw.TextStyle? style}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Text(text, style: style),
    );
  }

  /// Accepts "1500", "15:00", "15 00", etc., and returns HHmm (e.g. "1500").
  static String _fmtHHmm(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) return digits.substring(0, 4);
    return digits.padLeft(4, '0');
  }
}
