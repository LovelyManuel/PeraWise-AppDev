import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/db_helper.dart';
import '../data/sample_expenses.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  double _budget = 0;
  String _filterCategory = 'All';
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = true;
  static const _themePreferenceKey = 'peraWise_themeMode';

  // Read-only access for the screens
  List<Expense> get expenses {
    if (_filterCategory == 'All') return _expenses;
    return _expenses.where((e) => e.category == _filterCategory).toList();
  }

  double get budget => _budget;
  String get filterCategory => _filterCategory;
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;

  Future<void> loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    final savedMode = preferences.getString(_themePreferenceKey);
    switch (savedMode) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await preferences.setString(_themePreferenceKey, value);
  }

  // Total spent in the current month
  double get monthlyTotal {
    return monthlyExpenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  List<Expense> get monthlyExpenses {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList();
  }

  // Budget minus what was spent this month
  double get remaining => (_budget > 0 ? _budget : 15000.0) - monthlyTotal;

  // True when spending reached 80% of the budget
  bool get nearBudget => _budget > 0 && monthlyTotal >= _budget * 0.8;

  // Total per category this month (for the summary screen)
  Map<String, double> get categoryTotals {
    final totals = <String, double>{};
    for (final e in monthlyExpenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  // Load everything from SQLite (safe: won't crash if the database fails)
  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();
    try {
      await DbHelper.instance.seedSampleExpensesIfEmpty(
        sampleExpenses,
        sampleBudget,
      );
      _expenses = await DbHelper.instance.getAllExpenses();
      _budget = await DbHelper.instance.getBudget();
    } catch (e) {
      debugPrint('Database error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await DbHelper.instance.insertExpense(expense);
    await loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await DbHelper.instance.updateExpense(expense);
    await loadExpenses();
  }

  Future<void> deleteExpense(int id) async {
    await DbHelper.instance.deleteExpense(id);
    await loadExpenses();
  }

  Future<void> setBudget(double value) async {
    try {
      await DbHelper.instance.setBudget(value);
      _budget = value;
      notifyListeners();
    } catch (e) {
      debugPrint('Could not save budget: $e');
      rethrow;
    }
  }

  void setFilter(String category) {
    _filterCategory = category;
    notifyListeners();
  }
}
