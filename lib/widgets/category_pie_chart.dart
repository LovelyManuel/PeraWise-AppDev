import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../utils/app_strings.dart';

const Map<String, Color> categoryChartColors = {
  'Food': Color(0xFFE86A17),
  'Transport': Color(0xFF1E5631),
  'School': Color(0xFF2E7D4B),
  'Load': Color(0xFFB85C1A),
  'Other': Color(0xFF6E5A4F),
};

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({
    super.key,
    required this.categoryTotals,
    required this.hasExpenses,
    required this.language,
    this.title,
  });

  final Map<String, double> categoryTotals;
  final bool hasExpenses;
  final AppLanguage language;
  final String? title;

  static const List<String> _categories = [
    'Food',
    'Transport',
    'School',
    'Load',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(language);
    final total = _categories.fold<double>(
      0,
      (sum, category) => sum + (categoryTotals[category] ?? 0),
    );
    final legend = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _categories.map((category) {
        final amount = categoryTotals[category] ?? 0;
        final percent = total <= 0 ? 0 : (amount / total * 100).round();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: categoryChartColors[category],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  strings.category(category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${NumberFormat.decimalPattern(language.locale.toString()).format(percent)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackLegend = constraints.maxWidth < 320;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                ],
                if (stackLegend) ...[
                  SizedBox(height: 132, child: _buildChart()),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: legend),
                ] else
                  SizedBox(
                    height: 170,
                    child: Row(
                      children: [
                        Expanded(flex: 5, child: _buildChart()),
                        const SizedBox(width: 12),
                        Expanded(flex: 6, child: legend),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChart() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth.clamp(0.0, 132.0).toDouble();
        final content = hasExpenses
            ? PieChart(
                PieChartData(
                  sections: _categories
                      .where((category) => (categoryTotals[category] ?? 0) > 0)
                      .map(
                        (category) => PieChartSectionData(
                          value: categoryTotals[category]!,
                          color: categoryChartColors[category],
                          radius: size * 0.38,
                          showTitle: false,
                        ),
                      )
                      .toList(),
                  sectionsSpace: size * 0.015,
                  centerSpaceRadius: size * 0.22,
                  startDegreeOffset: -90,
                  borderData: FlBorderData(show: false),
                  pieTouchData: PieTouchData(enabled: false),
                ),
              )
            : Center(
                child: Text(
                  'No spending to show yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              );
        return Center(
          child: SizedBox.square(dimension: size, child: content),
        );
      },
    );
  }
}
