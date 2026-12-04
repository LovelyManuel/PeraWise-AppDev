import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../widgets/category_pie_chart.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totals = provider.categoryTotals;
    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 2);
    final total = totals.values.fold<double>(0, (sum, value) => sum + value);
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final highest = entries.isEmpty ? null : entries.first.key;

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Summary')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Category Summary',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                '${DateFormat.yMMMM().format(DateTime.now())} spending',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: isDark
                    ? const Color(0xFF1B4A2B)
                    : const Color(0xFF1E5631),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total spent',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        money.format(total),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSecondary,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CategoryPieChart(
                categoryTotals: provider.categoryTotals,
                isLoading: provider.isLoading,
              ),
              const SizedBox(height: 16),
              ...entries.map((entry) {
                final percentage = total <= 0 ? 0.0 : entry.value / total;
                final isHighest = entry.key == highest;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      entry.key,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (isHighest) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF4A3425)
                                              : const Color(0xFFFFE4CF),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          'Highest',
                                          style: TextStyle(
                                            color: isDark
                                                ? const Color(0xFFF0A35A)
                                                : const Color(0xFFE86A17),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Text(
                                money.format(entry.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: percentage,
                              minHeight: 10,
                              color: isHighest
                                  ? const Color(0xFFE86A17)
                                  : const Color(0xFF1E5631),
                              backgroundColor: isDark
                                  ? const Color(0xFF303830)
                                  : const Color(0xFFEAF3EC),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${(percentage * 100).toStringAsFixed(0)}% of total',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
