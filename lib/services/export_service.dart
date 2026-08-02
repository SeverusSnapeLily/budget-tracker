import 'package:excel/excel.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';import '../models/category.dart';
import '../models/expense.dart';
import 'budget_calculator.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportService {
  ExportService._();

  static final ExportService instance = ExportService._();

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

    final summary = BudgetCalculator().calculate(
      expenses,
      DateTime.now(),
    );

    sheet.appendRow([
      TextCellValue("SUMMARY"),
    ]);

    sheet.appendRow([
      TextCellValue("Green"),
      IntCellValue(summary.monthlyGreen),
    ]);

    sheet.appendRow([
      TextCellValue("Yellow"),
      IntCellValue(summary.monthlyYellow),
    ]);

    sheet.appendRow([
      TextCellValue("Red"),
      IntCellValue(summary.monthlyRed),
    ]);

    sheet.appendRow([]);

    sheet.appendRow([
      TextCellValue("Daily Total"),
      IntCellValue(summary.dailyTotal),
    ]);

    sheet.appendRow([
      TextCellValue("Weekly Total"),
      IntCellValue(summary.weeklyTotal),
    ]);

    sheet.appendRow([
      TextCellValue("Monthly Total"),
      IntCellValue(summary.monthlyTotal),
    ]);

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
    final font = await PdfGoogleFonts.notoSansRegular();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: font,
      ),
    );

    final summary = BudgetCalculator().calculate(
      expenses,
      DateTime.now(),
    );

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
                "₹${expense.amount}",
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 30),

          pw.Header(
            level: 1,
            child: pw.Text("Summary"),
          ),

          pw.Bullet(
            text: "Green: ₹${summary.monthlyGreen}",
          ),

          pw.Bullet(
            text: "Yellow: ₹${summary.monthlyYellow}",
          ),

          pw.Bullet(
            text: "Red: ₹${summary.monthlyRed}",
          ),

          pw.SizedBox(height: 20),

          pw.Bullet(
            text: "Daily Total: ₹${summary.dailyTotal}",
          ),

          pw.Bullet(
            text: "Weekly Total: ₹${summary.weeklyTotal}",
          ),

          pw.Bullet(
            text: "Monthly Total: ₹${summary.monthlyTotal}",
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