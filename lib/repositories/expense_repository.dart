import 'package:hive/hive.dart';

import '../models/expense.dart';

class ExpenseRepository {
  ExpenseRepository._();

  static final ExpenseRepository instance = ExpenseRepository._();

  Box<Expense> get _box => Hive.box<Expense>('expenses');

  Future<List<Expense>> getAllExpenses() async {
    return _box.values.toList();
  }

  Future<void> addExpense(Expense expense) async {
    await _box.add(expense);
  }

  Future<void> deleteExpense(Expense expense) async {
    await expense.delete();
  }

  Future<void> updateExpense(
    Expense oldExpense,
    Expense newExpense,
  ) async {
    final key = oldExpense.key;

    await _box.put(key, newExpense);
  }
}