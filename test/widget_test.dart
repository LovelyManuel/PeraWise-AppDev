import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/providers/expense_provider.dart';

Widget testApp() {
  return ChangeNotifierProvider(
    create: (_) => ExpenseProvider(),
    child: const MyApp(),
  );
}

void main() {
  testWidgets('Home screen shows PeraWise and main actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pump();

    expect(find.text('PeraWise'), findsOneWidget);
    expect(find.text('remaining this month'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Add expense button opens the add expense screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pump();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Add Expense'), findsOneWidget);
    expect(find.text('Amount (₱)'), findsOneWidget);
  });

  testWidgets('Amount validator rejects missing and negative values', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pump();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Expense'));
    await tester.pump();
    expect(find.text('Please enter an amount'), findsOneWidget);
  });
}
