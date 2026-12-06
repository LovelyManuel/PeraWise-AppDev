import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker/data/sample_expenses.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/providers/expense_provider.dart';
import 'package:expense_tracker/screens/expense_list_screen.dart';
import 'package:expense_tracker/screens/home_screen.dart';
import 'package:expense_tracker/screens/pin_entry_screen.dart';
import 'package:expense_tracker/screens/profile_screen.dart';
import 'package:expense_tracker/utils/app_strings.dart';
import 'package:expense_tracker/widgets/category_pie_chart.dart';

Widget testApp({Widget child = const HomeScreen()}) {
  return ChangeNotifierProvider(
    create: (_) => ExpenseProvider(),
    child: MaterialApp(home: child),
  );
}

class _TestExpenseProvider extends ExpenseProvider {
  _TestExpenseProvider(this._expenses);

  final List<Expense> _expenses;
  String _filterCategory = 'All';

  @override
  List<Expense> get expenses => _filterCategory == 'All'
      ? List.unmodifiable(_expenses)
      : List.unmodifiable(
          _expenses.where((expense) => expense.category == _filterCategory),
        );

  @override
  String get filterCategory => _filterCategory;

  @override
  AppLanguage get language => AppLanguage.enUS;

  @override
  void setFilter(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  @override
  Future<void> deleteExpense(int id) async {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}

void main() {
  testWidgets('Home screen shows PeraWise and main actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pump();

    expect(find.text('PeraWise'), findsOneWidget);
    expect(
      find.text('Saan Napunta ang Pera mo? PeraWise Knows!'),
      findsOneWidget,
    );
    expect(find.text('Spending breakdown'), findsOneWidget);
    expect(find.text('No spending to show yet'), findsOneWidget);
    expect(find.text('remaining this month'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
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

  testWidgets('Dashboard logout icon opens the shared logout confirmation', (
    WidgetTester tester,
  ) async {
    for (final theme in [ThemeData.light(), ThemeData.dark()]) {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ExpenseProvider(),
          child: MaterialApp(theme: theme, home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Log Out'));
      await tester.pumpAndSettle();

      expect(find.text('Log out?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Log Out'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.text('Log out?'))).brightness,
        theme.brightness,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Expense trash button confirms and deletes in both themes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final theme in [ThemeData.light(), ThemeData.dark()]) {
      await tester.pumpWidget(
        ChangeNotifierProvider<ExpenseProvider>(
          key: ValueKey(theme.brightness),
          create: (_) => _TestExpenseProvider([
            Expense(
              id: 1,
              amount: 1100,
              category: 'Food',
              date: DateTime(2026, 12, 5),
              note: 'Groceries',
            ),
            Expense(
              id: 2,
              amount: 120,
              category: 'Transport',
              date: DateTime(2026, 12, 4),
              note: 'Commute',
            ),
          ]),
          child: MaterialApp(theme: theme, home: const ExpenseListScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('₱1,100.00'), findsOneWidget);
      final deleteIcon = tester.widget<Icon>(
        find.descendant(
          of: find.byTooltip('Delete').first,
          matching: find.byType(Icon),
        ),
      );
      final editIcon = tester.widget<Icon>(
        find.descendant(
          of: find.byTooltip('Edit').first,
          matching: find.byType(Icon),
        ),
      );
      expect(deleteIcon.color, theme.colorScheme.error);
      expect(deleteIcon.size, editIcon.size);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete expense?'), findsOneWidget);
      expect(find.text('Groceries'), findsNWidgets(2));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Expense deleted'), findsOneWidget);
      expect(find.text('Groceries'), findsNothing);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Food'))
            .selected,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Amount validator rejects missing values', (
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

  testWidgets('PIN setup rejects PINs shorter than four digits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(child: const PinEntryScreen()));
    await tester.enterText(find.byType(TextFormField).first, '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Create PIN'));
    await tester.pump();

    expect(find.text('PIN must contain 4 to 6 digits'), findsNWidgets(2));
  });

  testWidgets('PIN screen displays the PeraWise logo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(child: const PinEntryScreen()));

    expect(find.image(const AssetImage('PeraWiselogo.jpg')), findsOneWidget);
  });

  testWidgets('PIN setup asks for matching confirmation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(child: const PinEntryScreen()));
    await tester.enterText(find.byType(TextFormField).at(0), '1234');
    await tester.enterText(find.byType(TextFormField).at(1), '4321');
    await tester.tap(find.widgetWithText(FilledButton, 'Create PIN'));
    await tester.pump();

    expect(find.text('PINs do not match. Please try again.'), findsOneWidget);
  });

  testWidgets('Profile shows PIN status, theme switch, and logout action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(child: const ProfileScreen()));

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('No PIN set'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Log Out'), 300);
    expect(find.text('Log Out'), findsOneWidget);
  });

  test('Translations distinguish the all-expenses filter from Other', () {
    final strings = AppStrings(AppLanguage.esES);

    expect(strings.category('All'), 'Todos');
    expect(strings.category('Other'), 'Otros');
    expect(strings.text('nav.overview'), 'Vista general');
  });

  test('Filipino translations and Flutter locale are supported', () {
    final strings = AppStrings(AppLanguage.filPH);

    expect(AppLanguage.fromCode('fil-PH'), AppLanguage.filPH);
    expect(strings.text('budget.title'), 'Badyet Buwan-buwan');
    expect(strings.category('Food'), 'Pagkain');
    expect(
      GlobalMaterialLocalizations.delegate.isSupported(
        AppLanguage.filPH.locale,
      ),
      isTrue,
    );
  });

  test('Dashboard greeting follows the local-time boundaries', () {
    expect(getGreeting(DateTime(2026, 12, 6, 4, 59)), 'Good evening');
    expect(getGreeting(DateTime(2026, 12, 6, 5)), 'Good morning');
    expect(getGreeting(DateTime(2026, 12, 6, 11, 59)), 'Good morning');
    expect(getGreeting(DateTime(2026, 12, 6, 12)), 'Good afternoon');
    expect(getGreeting(DateTime(2026, 12, 6, 16, 59)), 'Good afternoon');
    expect(getGreeting(DateTime(2026, 12, 6, 17)), 'Good evening');
  });

  test('December sample expenses have unique IDs and expected totals', () {
    final totals = <String, double>{};
    for (final expense in sampleExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }

    expect(sampleExpenses.length, 17);
    expect(sampleExpenses.map((expense) => expense.id).toSet().length, 17);
    expect(totals['Food'], 4250);
    expect(totals['Transport'], 2280);
    expect(totals['School'], 3160);
    expect(totals['Load'], 1550);
    final total = totals.values.fold<double>(0, (sum, value) => sum + value);
    expect(total, 11240);
    expect((totals['Food']! / total * 100).round(), 38);
    expect((totals['School']! / total * 100).round(), 28);
    expect((totals['Transport']! / total * 100).round(), 20);
    expect((totals['Load']! / total * 100).round(), 14);
    expect(
      sampleExpenses.every(
        (expense) => expense.date.year == 2026 && expense.date.month == 12,
      ),
      isTrue,
    );
  });

  testWidgets('Pie chart legend matches the sample spending percentages', (
    WidgetTester tester,
  ) async {
    final totals = <String, double>{};
    for (final expense in sampleExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: CategoryPieChart(
          categoryTotals: totals,
          hasExpenses: true,
          language: AppLanguage.enUS,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('School'), findsOneWidget);
    expect(find.text('Load'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
    expect(find.text('28%'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('14%'), findsOneWidget);
    expect(find.text('No spending to show yet'), findsNothing);
  });

  testWidgets('Pie chart fits phone and tablet widths in both themes', (
    WidgetTester tester,
  ) async {
    final totals = <String, double>{};
    for (final expense in sampleExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }

    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final viewport in [
      const Size(300, 800),
      const Size(390, 844),
      const Size(768, 1024),
    ]) {
      tester.view.physicalSize = viewport;
      for (final theme in [ThemeData.light(), ThemeData.dark()]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: CategoryPieChart(
              categoryTotals: totals,
              hasExpenses: true,
              language: AppLanguage.enUS,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final chartRect = tester.getRect(find.byType(PieChart));
        expect(chartRect.width, chartRect.height);
        expect(chartRect.width, lessThanOrEqualTo(132));

        final foodRect = tester.getRect(find.text('Food'));
        if (viewport.width < 320) {
          expect(chartRect.bottom, lessThanOrEqualTo(foodRect.top));
        } else {
          expect(chartRect.right, lessThanOrEqualTo(foodRect.left));
        }
      }
    }
    tester.view.resetPhysicalSize();
  });
}
