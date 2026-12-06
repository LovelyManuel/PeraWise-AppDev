import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/expense.dart';

class DbHelper {
  // One shared instance for the whole app
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  // Opens the database, or creates it the first time
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb('perawise.db');
    return _database!;
  }

  Future<Database> _initDb(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDb,
      onOpen: (db) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Creates the expenses table
  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<double> getBudget() async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['budget'],
    );
    if (result.isEmpty) return 0;
    return double.tryParse(result.first['value'] as String) ?? 0;
  }

  Future<void> setBudget(double value) async {
    await setSetting('budget', value.toString());
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSetting(String key) async {
    final db = await database;
    await db.delete('settings', where: 'key = ?', whereArgs: [key]);
  }

  // CREATE: add a new expense
  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return await db.insert('expenses', expense.toMap());
  }

  Future<void> seedSampleExpensesIfEmpty(List<Expense> expenses) async {
    final db = await database;
    await db.transaction((transaction) async {
      final seedStatus = await transaction.query(
        'settings',
        columns: ['value'],
        where: 'key = ?',
        whereArgs: ['sample_expenses_seeded'],
        limit: 1,
      );
      if (seedStatus.isNotEmpty) return;

      final existingExpenses = await transaction.query(
        'expenses',
        columns: ['id'],
        limit: 1,
      );
      if (existingExpenses.isEmpty) {
        for (final expense in expenses) {
          await transaction.insert('expenses', expense.toMap());
        }
        await transaction.insert(
          'settings',
          {'key': 'budget', 'value': '15000.0'},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await transaction.insert(
        'settings',
        {'key': 'sample_expenses_seeded', 'value': 'true'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<int> restoreExpense(Expense expense) async {
    final db = await database;
    return db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // READ: get all expenses, newest first
  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final result = await db.query('expenses', orderBy: 'date DESC');
    return result.map((map) => Expense.fromMap(map)).toList();
  }

  // UPDATE: edit an existing expense
  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // DELETE: remove an expense
  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
