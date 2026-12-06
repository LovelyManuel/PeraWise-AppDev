import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';
import '../widgets/category_pie_chart.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final colors = Theme.of(context).colorScheme;
    final totals = provider.categoryTotals;
    final hasExpenses = provider.currentMonthExpenses.isNotEmpty;
    final money = NumberFormat.currency(
      locale: provider.language.locale.toString(),
      symbol: '₱',
      decimalDigits: 2,
    );
    final total = totals.values.fold<double>(0, (sum, value) => sum + value);
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final highest = entries.isEmpty ? null : entries.first.key;

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('summary.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                strings.text('summary.heading'),
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                strings.text('summary.spending', {
                  'month': DateFormat.MMMM(provider.language.locale.toString())
                      .format(DateTime.now()),
                }),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Card(
                color: colors.primary,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.text('summary.total'),
                        style: const TextStyle(color: Color(0xFFEAF3EC)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        money.format(total),
                        style: const TextStyle(
                          color: Colors.white,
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
                categoryTotals: totals,
                hasExpenses: hasExpenses,
                language: provider.language,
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
                                      strings.category(entry.key),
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
                                          color:
                                              Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? const Color(0xFF493021)
                                              : const Color(0xFFFFE4CF),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          strings.text('summary.highest'),
                                          style: TextStyle(
                                            color: colors.secondary,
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
                              color:
                                  categoryChartColors[entry.key] ??
                                  colors.primary,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            strings.text('summary.percent', {
                              'percent': NumberFormat.decimalPattern(
                                provider.language.locale.toString(),
                              ).format((percentage * 100).round()),
                            }),
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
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
