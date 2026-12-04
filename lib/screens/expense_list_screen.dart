import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import 'add_expense_screen.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  static const _filters = [
    'All',
    'Food',
    'Transport',
    'School',
    'Load',
    'Other',
  ];

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 2);
    final expenses = provider.expenses;

    final filtered = provider.filterCategory == 'All'
        ? expenses
        : expenses
              .where((expense) => expense.category == provider.filterCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'All expenses',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: _filters.map((filter) {
                final selected = provider.filterCategory == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: isDark
                        ? const Color(0xFF72A67E)
                        : const Color(0xFF1E5631),
                    backgroundColor: isDark
                        ? const Color(0xFF303830)
                        : const Color(0xFFEAF3EC),
                    labelStyle: TextStyle(
                      color: selected
                          ? (isDark ? const Color(0xFF102318) : Colors.white)
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (_) =>
                        context.read<ExpenseProvider>().setFilter(filter),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: isDark
                              ? const Color(0xFF2A3B2D)
                              : const Color(0xFFEAF3EC),
                          child: Icon(
                            Icons.receipt_long_outlined,
                            size: 34,
                            color: isDark
                                ? const Color(0xFF72A67E)
                                : const Color(0xFF1E5631),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No expenses in this category',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Try another filter or add a new expense.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final expense = filtered[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Dismissible(
                          key: ValueKey(expense.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE86A17),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.delete,
                              color: Theme.of(context).colorScheme.onSecondary,
                            ),
                          ),
                          confirmDismiss: (_) => _confirmDelete(context),
                          onDismissed: (_) async {
                            await context.read<ExpenseProvider>().deleteExpense(
                              expense.id!,
                            );
                          },
                          child: Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isDark
                                    ? const Color(0xFF2A3B2D)
                                    : const Color(0xFFEAF3EC),
                                foregroundColor: isDark
                                    ? const Color(0xFF72A67E)
                                    : const Color(0xFF1E5631),
                                child: Icon(
                                  Icons.receipt_long_outlined,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                expense.note.isEmpty
                                    ? expense.category
                                    : expense.note,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${expense.category} • ${DateFormat.MMMd().format(expense.date)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    money.format(expense.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit',
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AddExpenseScreen(expense: expense),
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                      color: isDark
                                          ? const Color(0xFF72A67E)
                                          : const Color(0xFF1E5631),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
