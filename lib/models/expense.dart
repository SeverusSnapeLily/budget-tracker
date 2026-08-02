import 'package:hive/hive.dart';

import 'category.dart';

part 'expense.g.dart';

@HiveType(typeId: 1)
class Expense extends HiveObject {
  @HiveField(0)
  final int? id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final ExpenseCategory category;

  @HiveField(3)
  final String reason;

  @HiveField(4)
  final int amount;

  Expense({
    this.id,
    required this.date,
    required this.category,
    required this.reason,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'category': category.index,
      'reason': reason,
      'amount': amount,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      date: DateTime.parse(map['date']),
      category: ExpenseCategory.values[map['category']],
      reason: map['reason'],
      amount: map['amount'],
    );
  }
}