import 'package:flutter_test/flutter_test.dart';
import 'package:budget_tracker/main.dart';

void main() {
  testWidgets('App loads successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BudgetTrackerApp());

    expect(find.text('Budget Tracker'), findsOneWidget);
  });
}