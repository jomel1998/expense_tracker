import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/features/reports/presentation/providers/reports_providers.dart';

/// Builds and shares CSV / PDF exports of a [Report].
class ReportExportService {
  static final _date = DateFormat('yyyy-MM-dd HH:mm');

  /// Writes the report's transactions to a CSV file and opens the share sheet.
  Future<void> exportCsv(Report report) async {
    final rows = <List<String>>[
      ['Date', 'Type', 'Title', 'Category', 'Payment', 'Amount', 'Note'],
      for (final t in report.transactions)
        [
          _date.format(t.date),
          t.type.name,
          t.title,
          AppCategories.byId(t.categoryId).name,
          t.paymentMethod.label,
          t.amount.toStringAsFixed(2),
          t.note ?? '',
        ],
    ];
    final csv = rows.map((r) => r.map(_escape).join(',')).join('\n');

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/report_${report.period.name}.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)],
        subject: 'Transactions — ${report.period.label}');
  }

  /// Builds a PDF summary + transaction table and opens the share sheet.
  Future<void> exportPdf(Report report) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
              level: 0,
              text: 'Financial Report — ${report.period.label}'),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _pdfStat('Income', Currency.format(report.income)),
              _pdfStat('Expense', Currency.format(report.expense)),
              _pdfStat('Net', Currency.format(report.net)),
            ],
          ),
          pw.SizedBox(height: 16),
          if (report.topCategories.isNotEmpty) ...[
            pw.Text('Top Categories',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            for (final c in report.topCategories.take(8))
              pw.Bullet(
                  text: '${c.category.name}: ${Currency.format(c.total)}'),
            pw.SizedBox(height: 16),
          ],
          pw.Text('Transactions',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Title', 'Category', 'Type', 'Amount'],
            data: [
              for (final t in report.transactions)
                [
                  _date.format(t.date),
                  t.title,
                  AppCategories.byId(t.categoryId).name,
                  t.type.name,
                  Currency.format(t.amount),
                ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'report_${report.period.name}.pdf',
    );
  }

  pw.Widget _pdfStat(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.Text(value,
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  String _escape(String field) {
    if (field.contains(',') ||
        field.contains('"') ||
        field.contains('\n')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }
}
