import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../common/theme/app_colors.dart';
import '../../common/utils/formatter.dart';
import '../controller/home_page_controller.dart';

/// Gráfico de barras agrupadas mostrando receita x despesa por mês.
class MonthlyBarChart extends StatelessWidget {
  final List<MonthlySummary> summaries;

  const MonthlyBarChart({super.key, required this.summaries});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Resumo mensal',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (summaries.isEmpty)
          _buildEmptyState(context)
        else
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
              child: BarChart(_buildData(context)),
            ),
          ),
      ],
    );
  }

  BarChartData _buildData(BuildContext context) {
    final maxValue = summaries.fold<double>(0, (max, s) {
      final localMax = s.income > s.expense ? s.income : s.expense;
      return localMax > max ? localMax : max;
    });

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxValue == 0 ? 1 : maxValue * 1.2,
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            return BarTooltipItem(
              Formatter.formatCurrency(rod.toY),
              const TextStyle(color: Colors.white, fontSize: 11),
            );
          },
        ),
      ),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= summaries.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  Formatter.formatMonth(summaries[index].month),
                  style: const TextStyle(fontSize: 10),
                ),
              );
            },
          ),
        ),
      ),
      barGroups: [
        for (var i = 0; i < summaries.length; i++)
          BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: summaries[i].income,
                color: AppColors.income,
                width: 9,
                borderRadius: BorderRadius.circular(4),
              ),
              BarChartRodData(
                toY: summaries[i].expense,
                color: AppColors.expense,
                width: 9,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'Sem dados para o resumo mensal',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
