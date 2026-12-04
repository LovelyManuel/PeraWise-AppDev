import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import 'add_expense_screen.dart';
import 'budget_screen.dart';
import 'expense_list_screen.dart';
import 'summary_screen.dart';
import '../widgets/category_pie_chart.dart';

String getGreeting([DateTime? now]) {
  final time = now ?? DateTime.now();
  final hour = time.hour;

  if (hour >= 5 && hour < 12) return 'Good morning';
  if (hour >= 12 && hour < 17) return 'Good afternoon';
  return 'Good evening';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 2);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budget = provider.budget > 0 ? provider.budget : 15000.0;
    final spent = provider.monthlyTotal;
    final remaining = budget - spent;
    final progress = (spent / budget).clamp(0.0, 1.0);

    final body = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 32 : 20,
        isWide ? 28 : 18,
        isWide ? 32 : 20,
        100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getGreeting(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Saan Napunta ang Pera mo? PeraWise Knows!',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          _BudgetHero(
            spent: spent,
            remaining: remaining,
            budget: budget,
            progress: progress,
            money: money,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _QuickAction(
                icon: Icons.add,
                label: 'Add Expense',
                filled: true,
                onTap: () => _open(context, const AddExpenseScreen()),
              ),
              _QuickAction(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Set Budget',
                onTap: () => _open(context, const BudgetScreen()),
              ),
              _QuickAction(
                icon: Icons.pie_chart_outline,
                label: 'Summary',
                onTap: () => _open(context, const SummaryScreen()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CategoryPieChart(
            categoryTotals: provider.categoryTotals,
            isLoading: provider.isLoading,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                'Recent expenses',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _open(context, const ExpenseListScreen()),
                child: const Text(
                  'View all',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._recentExpenses(context, provider, money),
        ],
      ),
    );

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            const _DesktopSidebar(),
            Expanded(
              child: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: body),
                    Container(
                      width: 300,
                      margin: const EdgeInsets.fromLTRB(0, 28, 32, 32),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Monthly snapshot',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _SnapshotLine(
                                label: 'Budget',
                                value: money.format(budget),
                              ),
                              _SnapshotLine(
                                label: 'Spent',
                                value: money.format(spent),
                              ),
                              _SnapshotLine(
                                label: 'Remaining',
                                value: money.format(remaining),
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 9,
                                  color: isDark
                                      ? const Color(0xFF72A67E)
                                      : const Color(0xFF1E5631),
                                  backgroundColor: isDark
                                      ? const Color(0xFF303830)
                                      : const Color(0xFFEAF3EC),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'PeraWise',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _open(context, const SummaryScreen()),
            icon: const Icon(Icons.notifications_none),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Theme',
            icon: const Icon(Icons.brightness_6_outlined),
            onSelected: (mode) =>
                context.read<ExpenseProvider>().setThemeMode(mode),
            itemBuilder: (context) => const [
              PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text('System default'),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: const _MobileNavigation(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(context, const AddExpenseScreen()),
        backgroundColor: const Color(0xFFE86A17),
        foregroundColor: Theme.of(context).colorScheme.onSecondary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: body,
    );
  }

  static void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  static List<Widget> _recentExpenses(
    BuildContext context,
    ExpenseProvider provider,
    NumberFormat money,
  ) {
    final data = provider.monthlyExpenses;

    return data.take(6).map((expense) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF2A3B2D)
                  : const Color(0xFFEAF3EC),
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF72A67E)
                  : const Color(0xFF1E5631),
              child: Icon(_categoryIcon(expense.category), size: 20),
            ),
            title: Text(
              expense.note.isEmpty ? expense.category : expense.note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${expense.category} • ${DateFormat.MMMd().format(expense.date)}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Text(
              money.format(expense.amount),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}

class _BudgetHero extends StatelessWidget {
  const _BudgetHero({
    required this.spent,
    required this.remaining,
    required this.budget,
    required this.progress,
    required this.money,
  });

  final double spent;
  final double remaining;
  final double budget;
  final double progress;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final warning = spent >= budget;
    final near = spent >= budget * 0.8;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: isDark ? const Color(0xFF1B4A2B) : const Color(0xFF1E5631),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Monthly budget',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondary,
                    ),
                  ),
                ),
                if (near)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: warning
                          ? const Color(0xFFE86A17)
                          : const Color(0xFFF9A45A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      warning ? 'Over budget' : 'Near limit',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              money.format(remaining),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondary,
                fontSize: 34,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              'remaining this month',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondary,
              ),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                color: warning
                    ? const Color(0xFFE86A17)
                    : (isDark
                          ? const Color(0xFF72A67E)
                          : const Color(0xFFBBD8C2)),
                backgroundColor: isDark
                    ? const Color(0xFF303830)
                    : const Color(0xFF4D7959),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Spent ${money.format(spent)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
                ),
                Text(
                  'of ${money.format(budget)}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minWidth: 118),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: filled
              ? const Color(0xFFE86A17)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: filled
              ? null
              : Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: filled
                  ? Theme.of(context).colorScheme.onSecondary
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: filled
                    ? Theme.of(context).colorScheme.onSecondary
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SnapshotLine extends StatelessWidget {
  const _SnapshotLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 220,
      color: isDark ? const Color(0xFF171917) : const Color(0xFFF3EEE6),
      padding: const EdgeInsets.fromLTRB(18, 30, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 10),
            child: Text(
              'PeraWise',
              style: TextStyle(
                color: Color(0xFF1E5631),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 32),
          _SidebarItem(
            icon: Icons.home_outlined,
            label: 'Overview',
            selected: true,
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
          _SidebarItem(
            icon: Icons.receipt_long_outlined,
            label: 'Expenses',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
            ),
          ),
          _SidebarItem(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Budget',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetScreen()),
            ),
          ),
          _SidebarItem(
            icon: Icons.pie_chart_outline,
            label: 'Categories',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? const Color(0xFF2A3B2D) : const Color(0xFFEAF3EC))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? (isDark
                          ? const Color(0xFF72A67E)
                          : const Color(0xFF1E5631))
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? (isDark
                            ? const Color(0xFF72A67E)
                            : const Color(0xFF1E5631))
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BottomAppBar(
      height: 72,
      color: Theme.of(context).colorScheme.surface,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            tooltip: 'Home',
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            icon: Icon(
              Icons.home,
              color: isDark ? const Color(0xFF72A67E) : const Color(0xFF1E5631),
            ),
          ),
          IconButton(
            tooltip: 'Expenses',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
            ),
            icon: Icon(
              Icons.receipt_long_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 48),
          IconButton(
            tooltip: 'Budget',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetScreen()),
            ),
            icon: Icon(
              Icons.account_balance_wallet_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'Summary',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
            icon: Icon(
              Icons.pie_chart_outline,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _categoryIcon(String category) {
  switch (category) {
    case 'Transport':
      return Icons.directions_bus_outlined;
    case 'School':
      return Icons.school_outlined;
    case 'Load':
      return Icons.phone_android_outlined;
    default:
      return Icons.restaurant_outlined;
  }
}
