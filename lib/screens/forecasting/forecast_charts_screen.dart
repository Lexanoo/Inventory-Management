import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/product_model.dart';

class ForecastChartsScreen extends StatelessWidget {
  final ProductModel product;
  final Map<String, dynamic> forecastData;

  const ForecastChartsScreen({
    super.key,
    required this.product,
    required this.forecastData,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: Text('${product.name} - Forecast Charts'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sales Trend Chart
            if (forecastData['salesData'] != null &&
                (forecastData['salesData'] as List).isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sales Trend (Last 90 Days)',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 300,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: null,
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      value.toInt().toString(),
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 12,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 15,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      'Day ${value.toInt()}',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 10,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border(
                                bottom: BorderSide(
                                  color: textColor.withOpacity(0.3),
                                ),
                                left: BorderSide(
                                  color: textColor.withOpacity(0.3),
                                ),
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: List.generate(
                                  (forecastData['salesData'] as List).length,
                                  (index) => FlSpot(
                                    index.toDouble(),
                                    (forecastData['salesData'] as List)[index]
                                        .toDouble(),
                                  ),
                                ),
                                isCurved: true,
                                color:
                                    Theme.of(context).colorScheme.primary,
                                barWidth: 3,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (spot, percent, barData, index) {
                                    return FlDotCirclePainter(
                                      radius: 4,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      strokeWidth: 0,
                                    );
                                  },
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.1),
                                ),
                              ),
                            ],
                            minY: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Average Daily Sales: ${forecastData['averageDailySales'].toStringAsFixed(2)} units',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Stock Projection Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock Level Projection',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                          BarChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: null,
                            ),
                            titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final labels = [
                                    'Current',
                                    'Week 1',
                                    'Week 2',
                                    'Week 3',
                                    'Week 4'
                                  ];
                                  return Text(
                                    labels[value.toInt()],
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border(
                              bottom: BorderSide(
                                color: textColor.withOpacity(0.3),
                              ),
                              left: BorderSide(
                                color: textColor.withOpacity(0.3),
                              ),
                            ),
                          ),
                          barGroups: List.generate(
                            5,
                            (index) {
                              final projectedValues = [
                                product.currentStock.toDouble(),
                                (product.currentStock -
                                        (forecastData['averageDailySales'] * 7))
                                    .toDouble(),
                                (product.currentStock -
                                        (forecastData['averageDailySales'] * 14))
                                    .toDouble(),
                                (product.currentStock -
                                        (forecastData['averageDailySales'] * 21))
                                    .toDouble(),
                                (product.currentStock -
                                        (forecastData['averageDailySales'] * 28))
                                    .toDouble(),
                              ];

                              final value = projectedValues[index];
                              final isLow =
                                  value <= product.minStockLevel;

                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: value.clamp(0, double.infinity),
                                    color: isLow
                                        ? Colors.red
                                        : Theme.of(context)
                                            .colorScheme
                                            .primary,
                                    width: 16,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            },
                          ),
                          minY: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Above Min Stock',
                          style: TextStyle(color: textColor, fontSize: 12),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Below Min Stock',
                          style: TextStyle(color: textColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Key Metrics
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Key Metrics',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _MetricRow(
                      label: 'Current Stock:',
                      value: '${product.currentStock} units',
                      textColor: textColor,
                    ),
                    const SizedBox(height: 12),
                    _MetricRow(
                      label: 'Average Daily Sales:',
                      value:
                          '${forecastData['averageDailySales'].toStringAsFixed(2)} units/day',
                      textColor: textColor,
                    ),
                    const SizedBox(height: 12),
                    _MetricRow(
                      label: 'Projected Stock Days:',
                      value:
                          '${forecastData['projectedStockDays'].toStringAsFixed(1)} days',
                      textColor: textColor,
                    ),
                    const SizedBox(height: 12),
                    _MetricRow(
                      label: 'Recommended Reorder:',
                      value: '${forecastData['recommendedReorder']} units',
                      textColor: textColor,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;

  const _MetricRow({
    required this.label,
    required this.value,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: textColor, fontSize: 14),
        ),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
