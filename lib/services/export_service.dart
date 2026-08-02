import 'package:excel/excel.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../models/month_summary.dart';
import '../utils/currency_formatter.dart';
import 'expense_grouping.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportService {
  ExportService._();

  static final ExportService instance = ExportService._();

  final ExpenseGrouping _grouping = ExpenseGrouping();

  Future<void> exportExcel(List<Expense> expenses) async {
    final excel = Excel.createExcel();

    final sheet = excel['Expenses'];
    excel.delete('Sheet1');

    // Header
    sheet.appendRow([
      TextCellValue("Date"),
      TextCellValue("Category"),
      TextCellValue("Reason"),
      TextCellValue("Amount"),
    ]);

    for (final expense in expenses) {
      sheet.appendRow([
        TextCellValue(
          "${expense.date.day}/${expense.date.month}/${expense.date.year}",
        ),
        TextCellValue(_categoryName(expense.category)),
        TextCellValue(expense.reason),
        IntCellValue(expense.amount),
      ]);
    }

    sheet.appendRow([]);
    sheet.appendRow([]);

    // Summary is derived from every expense actually in this export,
    // grouped by month — not filtered against "today", so it stays
    // accurate no matter when the export is generated.
    final months = _grouping.groupByMonth(expenses);

    sheet.appendRow([
      TextCellValue("SUMMARY BY MONTH"),
    ]);

    sheet.appendRow([
      TextCellValue("Month"),
      TextCellValue("Green"),
      TextCellValue("Yellow"),
      TextCellValue("Red"),
      TextCellValue("Total"),
    ]);

    for (final month in months) {
      sheet.appendRow([
        TextCellValue(_monthLabel(month)),
        IntCellValue(month.green),
        IntCellValue(month.yellow),
        IntCellValue(month.red),
        IntCellValue(month.total),
      ]);
    }

    final bytes = excel.encode();

    if (bytes == null) return;

    final directory = await getTemporaryDirectory();

    final file = File(
      "${directory.path}/budget_tracker.xlsx",
    );

    await file.writeAsBytes(bytes);

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(file.path),
        ],
        text: "Budget Tracker Export",
      ),
    );
  }

  Future<void> exportPdf(List<Expense> expenses) async {
    final baseFont = await PdfGoogleFonts.notoSansRegular();
    final boldFont = await PdfGoogleFonts.notoSansBold();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: baseFont,
        bold: boldFont,
      ),
    );

    // Same month-by-month summary as the Excel export, covering the
    // full exported dataset rather than a snapshot relative to today.
    final months = _grouping.groupByMonth(expenses);

    final monthRows = months.map((month) {
      return [
        _monthLabel(month),
        CurrencyFormatter.rupees(month.green),
        CurrencyFormatter.rupees(month.yellow),
        CurrencyFormatter.rupees(month.red),
        CurrencyFormatter.rupees(month.total),
      ];
    }).toList();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              "Budget Tracker Report",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Table.fromTextArray(
            headers: const [
              "Date",
              "Category",
              "Reason",
              "Amount",
            ],

            data: expenses.map((expense) {
              return [
                "${expense.date.day}/${expense.date.month}/${expense.date.year}",
                _categoryName(expense.category),
                expense.reason,
                CurrencyFormatter.rupees(expense.amount),
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 30),

          pw.Header(
            level: 1,
            child: pw.Text("Summary by Month"),
          ),

          pw.Table.fromTextArray(
            headers: const [
              "Month",
              "Green",
              "Yellow",
              "Red",
              "Total",
            ],
            data: monthRows,
          ),
        ],
      ),
    );

    final bytes = await pdf.save();

    await Printing.sharePdf(
      bytes: bytes,
      filename:
          "budget_tracker_${DateTime.now().millisecondsSinceEpoch}.pdf",
    );
  }

  String _monthLabel(MonthSummary month) {
    return DateFormat("MMMM yyyy").format(month.monthStart);
  }

  String _categoryName(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.green:
        return "Green";

      case ExpenseCategory.yellow:
        return "Yellow";

      case ExpenseCategory.red:
        return "Red";
    }
  }
}