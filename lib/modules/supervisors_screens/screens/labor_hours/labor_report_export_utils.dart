import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';
import '../../../../models/labor_report_model.dart';

class LaborReportExportUtils {
  static Future<void> exportFullReportToExcel(LaborReportResponse data) async {
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Full Report'];

    // Header
    sheet.appendRow([
      TextCellValue('Enterprise'),
      TextCellValue('Project'),
      TextCellValue('Worker'),
      TextCellValue('Start Date'),
      TextCellValue('End Date'),
      TextCellValue('Regular Hours'),
      TextCellValue('Overtime Hours'),
      TextCellValue('Per Diem'),
      TextCellValue('Total Hours'),
    ]);

    for (var ent in data.enterprises) {
      for (var vac in ent.vacancies) {
        for (var worker in vac.workers) {
          sheet.appendRow([
            TextCellValue(ent.enterpriseName),
            TextCellValue(vac.projectName),
            TextCellValue(worker.userName),
            TextCellValue(_formatDate(worker.workedDateStart)),
            TextCellValue(_formatDate(worker.workedDateEnd)),
            DoubleCellValue(worker.hours),
            DoubleCellValue(worker.overtimeHours),
            DoubleCellValue(worker.perDiem),
            DoubleCellValue(worker.totalHours),
          ]);
        }
      }
    }

    final fileBytes = excel.save();
    if (fileBytes != null) {
      await _saveAndOpenFile('FullLaborReport.xlsx', fileBytes);
    }
  }

  static Future<void> exportSummaryReportToExcel(
    LaborReportResponse data,
  ) async {
    final excel = Excel.createExcel();
    final Sheet sheet = excel['Summary Report'];

    // Header
    sheet.appendRow([
      TextCellValue('Enterprise'),
      TextCellValue('Project/Vacancy'),
      TextCellValue('Workers Count'),
      TextCellValue('Total Regular Hours'),
      TextCellValue('Total Overtime Hours'),
      TextCellValue('Total Per Diem'),
      TextCellValue('Total Hours'),
    ]);

    for (var ent in data.enterprises) {
      for (var vac in ent.vacancies) {
        sheet.appendRow([
          TextCellValue(ent.enterpriseName),
          TextCellValue(vac.projectName),
          IntCellValue(vac.workers.length),
          DoubleCellValue(vac.totalRegular),
          DoubleCellValue(vac.totalOvertime),
          DoubleCellValue(vac.totalPerDiem),
          DoubleCellValue(vac.totalHours),
        ]);
      }
    }

    final fileBytes = excel.save();
    if (fileBytes != null) {
      await _saveAndOpenFile('SummaryLaborReport.xlsx', fileBytes);
    }
  }

  static Future<void> exportGlobalPdf(LaborReportResponse data) async {
    final pdf = pw.Document();

    // Summary Table Data
    final summaryHeaders = [
      'Vacancy',
      'People',
      'Regular',
      'Overtime',
      'Per Diem',
      'Total',
    ];
    final summaryData = <List<String>>[];
    for (var ent in data.enterprises) {
      for (var vac in ent.vacancies) {
        summaryData.add([
          "${ent.enterpriseName} - ${vac.projectName}",
          vac.workers.length.toString(),
          vac.totalRegular.toStringAsFixed(1),
          vac.totalOvertime.toStringAsFixed(1),
          "\$${vac.totalPerDiem.toStringAsFixed(2)}",
          vac.totalHours.toStringAsFixed(1),
        ]);
      }
    }

    // Full Report Table Data (Might be large, handling pagination automatically by pw.TableHelper or MultiPage)
    final fullHeaders = ['Worker', 'Vacancy', 'Reg', 'OT', 'Per Diem', 'Total'];
    final fullData = <List<String>>[];
    for (var ent in data.enterprises) {
      for (var vac in ent.vacancies) {
        for (var w in vac.workers) {
          fullData.add([
            w.userName,
            vac.projectName,
            w.hours.toStringAsFixed(1),
            w.overtimeHours.toStringAsFixed(1),
            "\$${w.perDiem.toStringAsFixed(2)}",
            w.totalHours.toStringAsFixed(1),
          ]);
        }
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Labor Hours Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Paragraph(
              text:
                  'Generated on: ${_formatDate(DateTime.now().toIso8601String())}',
            ),

            pw.SizedBox(height: 20),
            pw.Header(level: 1, text: 'Summary by Project/Vacancy'),
            pw.TableHelper.fromTextArray(
              headers: summaryHeaders,
              data: summaryData,
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.orange),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey300),
                ),
              ),
              cellAlignment: pw.Alignment.centerLeft,
              cellAlignments: {
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
                5: pw.Alignment.centerRight,
              },
            ),

            pw.SizedBox(height: 30),
            pw.Header(level: 1, text: 'Full Detail Report'),
            pw.TableHelper.fromTextArray(
              headers: fullHeaders,
              data: fullData,
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey300),
                ),
              ),
              cellAlignment: pw.Alignment.centerLeft,
              cellAlignments: {
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
                5: pw.Alignment.centerRight,
              },
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'LaborReport_Global.pdf',
    );
  }

  static String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static Future<void> _saveAndOpenFile(String fileName, List<int> bytes) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      await OpenFile.open(file.path);
    } catch (e) {
      // print('Error saving file: $e');
    }
  }
}
