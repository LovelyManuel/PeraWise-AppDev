import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';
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

  Future<bool> _confirmDelete(BuildContext context, Expense expense) async {
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.text('list.deleteTitle')),
        content: Text(
          expense.note.isEmpty
              ? strings.category(expense.category)
              : expense.note,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.text('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.text('common.delete')),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _confirmAndDelete(BuildContext context, Expense expense) async {
    final confirmed = await _confirmDelete(context, expense);
    if (!confirmed || !context.mounted) return;
    await _deleteWithUndo(context, expense);
  }

  Future<void> _deleteWithUndo(BuildContext context, Expense expense) async {
    final messenger = ScaffoldMessenger.of(context);
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    try {
      await context.read<ExpenseProvider>().deleteExpense(expense.id!);
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(strings.text('list.deleted')),
          action: SnackBarAction(
            label: strings.text('list.undo'),
            onPressed: () async {
              if (!context.mounted) return;
              try {
                await context.read<ExpenseProvider>().restoreExpense(expense);
              } catch (error) {
                if (!context.mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      strings.text('list.restoreError', {'error': '$error'}),
                    ),
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(strings.text('list.deleteError', {'error': '$error'})),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final colors = Theme.of(context).colorScheme;
    final money = NumberFormat.currency(
      locale: provider.language.locale.toString(),
      symbol: '₱',
      decimalDigits: 2,
    );
    final expenses = provider.expenses;
    final filtered = provider.filterCategory == 'All'
        ? expenses
        : expenses
              .where((expense) => expense.category == provider.filterCategory)
              .toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('list.title'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                strings.text('list.heading'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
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
                    label: Text(strings.category(filter)),
                    selected: selected,
                    selectedColor: colors.primary,
                    backgroundColor: colors.surfaceContainerHighest,
                    labelStyle: TextStyle(
                      color: selected ? colors.onPrimary : colors.onSurface,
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
                          backgroundColor: colors.surfaceContainerHighest,
                          child: Icon(
                            Icons.receipt_long_outlined,
                            size: 34,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          strings.text('list.emptyTitle'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          strings.text('list.emptyHint'),
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final expense = filtered[index];
                      final tile = Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.surfaceContainerHighest,
                            foregroundColor: colors.primary,
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            expense.note.isEmpty
                                ? expense.category
                                : expense.note,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${strings.category(expense.category)} • ${DateFormat.MMMd(provider.language.locale.toString()).format(expense.date)}',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 100,
                                ),
                                child: Text(
                                  money.format(expense.amount),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: strings.text('common.edit'),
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
                                  color: colors.primary,
                                ),
                              ),
                              IconButton(
                                tooltip: strings.text('common.delete'),
                                onPressed: () =>
                                    _confirmAndDelete(context, expense),
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: colors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Dismissible(
                          key: ValueKey(expense.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: colors.secondary,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.delete,
                              color: colors.onSecondary,
                            ),
                          ),
                          confirmDismiss: (_) =>
                              _confirmDelete(context, expense),
                          onDismissed: (_) => _deleteWithUndo(context, expense),
                          child: tile,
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
