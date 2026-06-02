import 'package:fin_tracker/ccomponents/my_gradient.dart';
import 'package:fin_tracker/models/model_transaction.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

class StatisticPage extends StatelessWidget {
  const StatisticPage({super.key});

  @override
  Widget build(BuildContext context) {
    final historyBox = Hive.box<Model_Trancaction>('history');
    final transactions = historyBox.values.toList();

    final income = transactions
        .where((item) => item.type == 'income')
        .fold<double>(0, (sum, item) => sum + item.amount);
    final outcome = transactions
        .where((item) => item.type != 'income')
        .fold<double>(0, (sum, item) => sum + item.amount);

    final hasData = income > 0 || outcome > 0;
    final total = income + outcome;
    final incomePercent = total > 0 ? (income / total * 100) : 0.0;
    final outcomePercent = total > 0 ? (outcome / total * 100) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Settings',
          ),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      body: Center(
        child: hasData
            ? Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: appSurfaceColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFE9DCCA)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Money flow',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: appTextColor,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 48,
                          sections: [
                            if (income > 0)
                              PieChartSectionData(
                                value: income,
                                color: appAccentColor,
                                title: incomePercent >= 15
                                    ? '${incomePercent.toStringAsFixed(0)}%'
                                    : '',
                                titleStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            if (outcome > 0)
                              PieChartSectionData(
                                value: outcome,
                                color: const Color(0xFFC65D45),
                                title: outcomePercent >= 15
                                    ? '${outcomePercent.toStringAsFixed(0)}%'
                                    : '',
                                titleStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        _LegendDot(
                          color: appAccentColor,
                          label: 'Income',
                          value: income,
                        ),
                        _LegendDot(
                          color: const Color(0xFFC65D45),
                          label: 'Outcome',
                          value: outcome,
                        ),
                      ],
                    ),
                  ],
                ),
              )
            : Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: appSurfaceColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFE9DCCA)),
                ),
                child: const Text('No statistics yet'),
              ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final double value;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: appSurfaceMutedColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ${_formatNumber(value)} KGS',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: appTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatNumber(double value) {
  final str = value.toStringAsFixed(0);
  final regExp = RegExp(r'\B(?=(\d{3})+(?!\d))');
  return str.replaceAll(regExp, ' ');
}
