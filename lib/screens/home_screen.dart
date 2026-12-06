import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';
import '../widgets/category_pie_chart.dart';
import 'add_expense_screen.dart';
import 'budget_screen.dart';
import 'expense_list_screen.dart';
import 'profile_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final money = NumberFormat.currency(
      locale: provider.language.locale.toString(),
      symbol: '₱',
      decimalDigits: 2,
    );
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final colors = Theme.of(context).colorScheme;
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
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.onSurfaceVariant),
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
            strings: strings,
          ),
          const SizedBox(height: 16),
          CategoryPieChart(
            title: 'Spending breakdown',
            categoryTotals: provider.categoryTotals,
            hasExpenses: provider.currentMonthExpenses.isNotEmpty,
            language: provider.language,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _QuickAction(
                icon: Icons.add,
                label: strings.text('action.addExpense'),
                filled: true,
                onTap: () => _open(context, const AddExpenseScreen()),
              ),
              _QuickAction(
                icon: Icons.account_balance_wallet_outlined,
                label: strings.text('action.setBudget'),
                onTap: () => _open(context, const BudgetScreen()),
              ),
              _QuickAction(
                icon: Icons.pie_chart_outline,
                label: strings.text('action.categorySummary'),
                onTap: () => _open(context, const SummaryScreen()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                strings.text('home.recent'),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _open(context, const ExpenseListScreen()),
                child: Text(
                  strings.text('home.viewAll'),
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._recentExpenses(provider, money, colors, strings),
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
                                strings.text('home.monthlySnapshot'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _SnapshotLine(
                                label: strings.text('home.monthlyBudget'),
                                value: money.format(budget),
                              ),
                              _SnapshotLine(
                                label: strings.text('home.spent'),
                                value: money.format(spent),
                              ),
                              _SnapshotLine(
                                label: strings.text('home.remaining'),
                                value: money.format(remaining),
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 9,
                                  color: colors.primary,
                                  backgroundColor:
                                      colors.surfaceContainerHighest,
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
          style: TextStyle(color: colors.primary, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: strings.text(
              provider.isDarkMode ? 'profile.lightMode' : 'profile.darkMode',
            ),
            onPressed: () => _toggleDarkMode(context, !provider.isDarkMode),
            icon: Icon(
              provider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
          IconButton(
            tooltip: strings.text('profile.logout'),
            onPressed: () => ProfileScreen.confirmLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      bottomNavigationBar: const _MobileNavigation(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(context, const AddExpenseScreen()),
        backgroundColor: const Color(0xFFE86A17),
        foregroundColor: Colors.white,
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

  static Future<void> _toggleDarkMode(BuildContext context, bool value) async {
    try {
      await context.read<ExpenseProvider>().setDarkMode(value);
    } catch (error) {
      if (!context.mounted) return;
      final strings = AppStrings(context.read<ExpenseProvider>().language);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.text('profile.darkError', {'error': '$error'})),
        ),
      );
    }
  }

  static List<Widget> _recentExpenses(
    ExpenseProvider provider,
    NumberFormat money,
    ColorScheme colors,
    AppStrings strings,
  ) {
    return provider.allExpenses.take(6).map((expense) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colors.surfaceContainerHighest,
              foregroundColor: colors.primary,
              child: Icon(_categoryIcon(expense.category), size: 20),
            ),
            title: Text(
              expense.note.isEmpty
                  ? strings.category(expense.category)
                  : expense.note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${strings.category(expense.category)} • ${DateFormat.MMMd(provider.language.locale.toString()).format(expense.date)}',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            trailing: Text(
              money.format(expense.amount),
              style: const TextStyle(fontWeight: FontWeight.w800),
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
    required this.strings,
  });

  final double spent;
  final double remaining;
  final double budget;
  final double progress;
  final NumberFormat money;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final warning = spent >= budget;
    final near = spent >= budget * 0.8;

    return Card(
      color: colors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.text('home.monthlyBudget'),
                    style: const TextStyle(color: Color(0xFFEAF3EC)),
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
                      warning
                          ? strings.text('home.overBudget')
                          : strings.text('home.nearLimit'),
                      style: const TextStyle(
                        color: Colors.white,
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
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              strings.text('home.remainingMonth'),
              style: const TextStyle(color: Color(0xFFEAF3EC)),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                color: warning ? const Color(0xFFE86A17) : Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${strings.text('home.spent')} ${money.format(spent)}',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  '${strings.text('home.of')} ${money.format(budget)}',
                  style: const TextStyle(color: Color(0xFFEAF3EC)),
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
              : Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: filled
                  ? Colors.white
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: filled
                    ? Colors.white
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
    final provider = context.watch<ExpenseProvider>();
    final colors = Theme.of(context).colorScheme;
    final strings = AppStrings(provider.language);
    return Container(
      width: 220,
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(18, 30, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(
              'PeraWise',
              style: TextStyle(
                color: colors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 32),
          _SidebarItem(
            icon: Icons.home_outlined,
            label: strings.text('nav.overview'),
            selected: true,
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
          _SidebarItem(
            icon: Icons.receipt_long_outlined,
            label: strings.text('nav.expenses'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
            ),
          ),
          _SidebarItem(
            icon: Icons.account_balance_wallet_outlined,
            label: strings.text('nav.budget'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetScreen()),
            ),
          ),
          _SidebarItem(
            icon: Icons.pie_chart_outline,
            label: strings.text('nav.categories'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
          ),
          _SidebarItem(
            icon: Icons.person_outline,
            label: strings.text('nav.profile'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          const Spacer(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            leading: Icon(
              provider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: colors.primary,
            ),
            title: Text(strings.text('profile.darkMode')),
            trailing: Switch(
              value: provider.isDarkMode,
              onChanged: (value) => HomeScreen._toggleDarkMode(context, value),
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
    final colors = Theme.of(context).colorScheme;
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
                ? colors.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: selected ? colors.primary : colors.onSurfaceVariant,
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
    final colors = Theme.of(context).colorScheme;
    final strings = AppStrings(context.watch<ExpenseProvider>().language);
    return BottomAppBar(
      height: 72,
      color: Theme.of(context).brightness == Brightness.dark
          ? colors.surface
          : const Color(0xFFFAF7F2),
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            tooltip: strings.text('nav.home'),
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            icon: Icon(Icons.home, color: colors.primary),
          ),
          IconButton(
            tooltip: strings.text('nav.expenses'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseListScreen()),
            ),
            icon: Icon(
              Icons.receipt_long_outlined,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 48),
          IconButton(
            tooltip: strings.text('nav.budget'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetScreen()),
            ),
            icon: Icon(
              Icons.account_balance_wallet_outlined,
              color: colors.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: strings.text('nav.summary'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SummaryScreen()),
            ),
            icon: Icon(Icons.pie_chart_outline, color: colors.onSurfaceVariant),
          ),
          IconButton(
            tooltip: strings.text('nav.profile'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            icon: Icon(Icons.person_outline, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

String getGreeting([DateTime? dateTime]) {
  final hour = (dateTime ?? DateTime.now()).hour;
  if (hour >= 5 && hour < 12) return 'Good morning';
  if (hour >= 12 && hour < 17) return 'Good afternoon';
  return 'Good evening';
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
