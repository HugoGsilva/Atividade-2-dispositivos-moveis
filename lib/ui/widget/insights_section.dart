import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../common/theme/app_colors.dart';
import '../../common/utils/formatter.dart';
import '../controller/home_page_controller.dart';
import 'monthly_bar_chart.dart';

/// Seção de análise do dashboard: card com donut (receitas x despesas) e card
/// com o resumo mensal em barras. Substitui o antigo carrossel/SummaryChart.
class InsightsSection extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final List<MonthlySummary> monthlySummaries;

  const InsightsSection({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
    required this.monthlySummaries,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _card(context, child: _buildDistribution(context)),
          const SizedBox(height: 12),
          _card(
            context,
            child: SizedBox(
              height: 220,
              child: MonthlyBarChart(summaries: monthlySummaries),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: child,
    );
  }

  Widget _buildDistribution(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasData = totalIncome > 0 || totalExpense > 0;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 380;
    final donutSize = isCompact ? 96.0 : 120.0;
    final donutCenter = isCompact ? 30.0 : 38.0;
    final donutRadius = isCompact ? 14.0 : 18.0;
    final donutGap = isCompact ? 14.0 : 20.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.donut_large, color: colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text('Distribuição', style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 16),
        if (!hasData)
          _emptyDistribution(context)
        else
          Row(
            children: [
              SizedBox(
                width: donutSize,
                height: donutSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: donutCenter,
                        startDegreeOffset: -90,
                        sections: [
                          PieChartSectionData(
                            value: totalIncome,
                            color: AppColors.income,
                            radius: donutRadius,
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            value: totalExpense,
                            color: AppColors.expense,
                            radius: donutRadius,
                            showTitle: false,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Saldo',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        Text(
                          Formatter.formatCurrency(totalIncome - totalExpense),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: donutGap),
              Expanded(
                child: Column(
                  children: [
                    _legendRow(
                      context,
                      AppColors.income,
                      'Receitas',
                      totalIncome,
                    ),
                    const SizedBox(height: 12),
                    _legendRow(
                      context,
                      AppColors.expense,
                      'Despesas',
                      totalExpense,
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _legendRow(
    BuildContext context,
    Color color,
    String label,
    double value,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              Formatter.formatCurrency(value),
              maxLines: 1,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyDistribution(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 120,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insert_chart_outlined,
              size: 36,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 8),
            Text(
              'Sem dados para exibir',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
