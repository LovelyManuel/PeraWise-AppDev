import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({
    super.key,
    required this.categoryTotals,
    this.isLoading = false,
  });

  final Map<String, double> categoryTotals;
  final bool isLoading;

  static const Map<String, Color> categoryColors = {
    'Food': Color(0xFF1E5631),
    'Transport': Color(0xFFE86A17),
    'School': Color(0xFF72A67E),
    'Load': Color(0xFFF0A35A),
    'Other': Color(0xFF9DAA98),
  };

  static const List<String> categories = [
    'Food',
    'Transport',
    'School',
    'Load',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final totals = <String, double>{
      for (final category in categories) category: 0,
    };

    for (final entry in categoryTotals.entries) {
      final category = categories.contains(entry.key) ? entry.key : 'Other';
      totals[category] = (totals[category] ?? 0) + entry.value;
    }

    final total = totals.values.fold<double>(0, (sum, value) => sum + value);
    final hasExpenses = total > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spending breakdown',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const SizedBox(
                height: 150,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!hasExpenses)
              SizedBox(
                height: 150,
                child: Center(
                  child: Text(
                    'No spending to show yet',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              Row(
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 38,
                        sections: categories
                            .where((category) {
                              return (totals[category] ?? 0) > 0;
                            })
                            .map((category) {
                              final value = totals[category] ?? 0;
                              return PieChartSectionData(
                                value: value,
                                color: categoryColors[category],
                                radius: 38,
                                title: '',
                              );
                            })
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Wrap(
                      runSpacing: 8,
                      spacing: 12,
                      children: categories
                          .where((category) {
                            return (totals[category] ?? 0) > 0;
                          })
                          .map((category) {
                            final value = totals[category] ?? 0;
                            final percentage = value / total * 100;
                            return SizedBox(
                              width: 118,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: categoryColors[category],
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '$category ${percentage.toStringAsFixed(0)}%',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          })
                          .toList(),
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
