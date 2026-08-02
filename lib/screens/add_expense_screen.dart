import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({
    super.key,
    this.expense,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  static const _sectionTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  final _formKey = GlobalKey<FormState>();

  DateTime _selectedDate = DateTime.now();
  ExpenseCategory _selectedCategory = ExpenseCategory.green;

  final TextEditingController _reasonController =
      TextEditingController();

  final TextEditingController _amountController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.expense != null) {
      _selectedDate = widget.expense!.date;
      _selectedCategory = widget.expense!.category;
      _reasonController.text = widget.expense!.reason;
      _amountController.text =
          widget.expense!.amount.toString();
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = int.tryParse(_amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a valid amount."),
        ),
      );
      return;
    }

    final expense = Expense(
      date: _selectedDate,
      category: _selectedCategory,
      reason: _reasonController.text.trim(),
      amount: amount,
    );


    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.expense == null
              ? "Expense saved!"
              : "Expense updated!",
        ),
      ),
    );

    Navigator.pop(context, expense);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense == null
              ? "Add Expense"
              : "Edit Expense",
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  "Date",
                  style: _sectionTitleStyle,
                ),

                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _formatDate(_selectedDate),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  "Category",
                  style: _sectionTitleStyle,
                ),

                const SizedBox(height: 12),

                SegmentedButton<ExpenseCategory>(
                  segments: const [
                    ButtonSegment(
                      value: ExpenseCategory.green,
                      icon: Icon(
                        Icons.circle,
                        color: Colors.green,
                      ),
                      label: Text("Green"),
                    ),
                    ButtonSegment(
                      value: ExpenseCategory.yellow,
                      icon: Icon(
                        Icons.circle,
                        color: Colors.amber,
                      ),
                      label: Text("Yellow"),
                    ),
                    ButtonSegment(
                      value: ExpenseCategory.red,
                      icon: Icon(
                        Icons.circle,
                        color: Colors.red,
                      ),
                      label: Text("Red"),
                    ),
                  ],
                  selected: {_selectedCategory},
                  onSelectionChanged: (selected) {
                    setState(() {
                      _selectedCategory = selected.first;
                    });
                  },
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _reasonController,
                  decoration: const InputDecoration(
                    labelText: "Reason",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return "Please enter a reason.";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      TextInputType.number,
                  decoration: const InputDecoration(
                    prefixText: "₹ ",
                    labelText: "Amount",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return "Please enter an amount.";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveExpense,
                    icon: const Icon(Icons.save),
                    label: Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      child: Text(
                        widget.expense == null
                            ? "Save Expense"
                            : "Update Expense",
                        style: const TextStyle(
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}