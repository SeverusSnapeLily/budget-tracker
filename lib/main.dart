import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/category.dart';
import 'models/expense.dart';
import 'screens/home_screen.dart';
import 'services/theme_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(ExpenseCategoryAdapter());
  Hive.registerAdapter(ExpenseAdapter());

  await Hive.openBox<Expense>('expenses');

  final isDark = await ThemeService.isDarkMode();

  runApp(
    BudgetTrackerApp(
      darkMode: isDark,
    ),
  );
}


class BudgetTrackerApp extends StatefulWidget {
  final bool darkMode;

  const BudgetTrackerApp({
    super.key,
    required this.darkMode,
  });

  @override
  State<BudgetTrackerApp> createState() =>
      _BudgetTrackerAppState();
}


class _BudgetTrackerAppState
    extends State<BudgetTrackerApp> {

  late bool _darkMode;


  @override
  void initState() {
    super.initState();

    _darkMode = widget.darkMode;
  }


  Future<void> toggleTheme() async {
    setState(() {
      _darkMode = !_darkMode;
    });

    await ThemeService.saveDarkMode(_darkMode);
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: "Budget Tracker",

      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.light,
      ),

      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
      ),

      themeMode: _darkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      home: HomeScreen(
        darkMode: _darkMode,
        onThemeChanged: toggleTheme,
      ),
    );
  }
}