import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../database/db_helper.dart';
import '../data/sample_expenses.dart';
import '../models/expense.dart';
import '../utils/app_strings.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  double _budget = 0;
  String _filterCategory = 'All';
  String? _pinCredential;
  bool _isDarkMode = false;
  bool _isUnlocked = false;
  bool _isReady = false;
  AppLanguage _language = AppLanguage.enUS;

  // Read-only access for the screens
  List<Expense> get expenses {
    if (_filterCategory == 'All') return _expenses;
    return _expenses.where((e) => e.category == _filterCategory).toList();
  }

  List<Expense> get allExpenses => List.unmodifiable(_expenses);

  double get budget => _budget;
  String get filterCategory => _filterCategory;
  bool get isDarkMode => _isDarkMode;
  bool get isUnlocked => _isUnlocked;
  bool get isReady => _isReady;
  bool get hasPin => _pinCredential != null && _pinCredential!.isNotEmpty;
  AppLanguage get language => _language;

  List<Expense> get currentMonthExpenses {
    final now = DateTime.now();
    return List.unmodifiable(
      _expenses.where(
        (expense) =>
            expense.date.year == now.year && expense.date.month == now.month,
      ),
    );
  }

  // Total spent in the current month
  double get monthlyTotal =>
      currentMonthExpenses.fold(0.0, (sum, expense) => sum + expense.amount);

  // Budget minus what was spent this month
  double get remaining => _budget - monthlyTotal;

  // True when spending reached 80% of the budget
  bool get nearBudget => _budget > 0 && monthlyTotal >= _budget * 0.8;

  // Total per category this month (for the summary screen)
  Map<String, double> get categoryTotals {
    final totals = <String, double>{};
    for (final expense in currentMonthExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  // Load everything from SQLite (safe: won't crash if the database fails)
  Future<void> loadExpenses() async {
    try {
      await DbHelper.instance.seedSampleExpensesIfEmpty(sampleExpenses);
      _expenses = await DbHelper.instance.getAllExpenses();
      _budget = await DbHelper.instance.getBudget();
      _pinCredential = await DbHelper.instance.getSetting('pin_credential');
      _isDarkMode = await DbHelper.instance.getSetting('dark_mode') == 'true';
      _language = AppLanguage.fromCode(
        await DbHelper.instance.getSetting('language'),
      );
    } catch (e) {
      debugPrint('Database error: $e');
    } finally {
      _isReady = true;
      notifyListeners();
    }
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

  Future<void> restoreExpense(Expense expense) async {
    await DbHelper.instance.restoreExpense(expense);
    await loadExpenses();
  }

  Future<void> setPin(String pin) async {
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      throw ArgumentError('PIN must contain 4 to 6 digits.');
    }

    final random = Random.secure();
    final salt = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final digest = sha256.convert(utf8.encode('$salt:$pin')).toString();
    final credential = '$salt:$digest';
    await DbHelper.instance.setSetting('pin_credential', credential);
    _pinCredential = credential;
    _isUnlocked = true;
    notifyListeners();
  }

  bool unlockWithPin(String pin) {
    if (!_matchesPin(pin)) return false;
    _isUnlocked = true;
    notifyListeners();
    return true;
  }

  bool _matchesPin(String pin) {
    if (!hasPin) return false;
    final parts = _pinCredential!.split(':');
    if (parts.length != 2) return false;
    final digest = sha256.convert(utf8.encode('${parts[0]}:$pin')).toString();
    return digest == parts[1];
  }

  Future<void> changePin(String currentPin, String newPin) async {
    if (hasPin && !_matchesPin(currentPin)) {
      throw ArgumentError('Current PIN is incorrect.');
    }
    await setPin(newPin);
  }

  Future<void> resetPin() async {
    await DbHelper.instance.deleteSetting('pin_credential');
    _pinCredential = null;
    _isUnlocked = false;
    notifyListeners();
  }

  void logout() {
    _isUnlocked = false;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    await DbHelper.instance.setSetting('dark_mode', value.toString());
    _isDarkMode = value;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage value) async {
    await DbHelper.instance.setSetting('language', value.code);
    _language = value;
    notifyListeners();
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
