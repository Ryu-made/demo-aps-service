import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/reports_summary.dart';
import '../providers/reports_provider.dart';

class EquipmentUtilizationChart extends ConsumerWidget {
  const EquipmentUtilizationChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final async = ref.watch(reportsSummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('설비 가동률', style: tt.titleMedium),
        const SizedBox(height: 16),
        async.when(
          loading: () => const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => SizedBox(
            height: 220,
            child: Center(child: Text('오류: $e', style: tt.bodySmall)),
          ),
          data: (summary) =>
              _Chart(data: summary.equipmentUtilization, labelStyle: tt.bodySmall),
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.data, required this.labelStyle});

  final List<EquipmentUtilization> data;
  final TextStyle? labelStyle;

  static const _green = Color(0xFF43A047);
  static const _orange = Color(0xFFFB8C00);
  static const _red = Color(0xFFE53935);

  static Color _barColor(double v) =>
      v >= 80 ? _green : v >= 60 ? _orange : _red;

  @override
  Widget build(BuildContext context) {
    final style = labelStyle?.copyWith(color: Colors.white70);

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: 100,
          minY: 0,
          barGroups: List.generate(data.length, (i) {
            final value = data[i].utilization;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: value,
                  color: _barColor(value),
                  width: 28,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= data.length) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      data[i].name,
                      textAlign: TextAlign.center,
                      style: style,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value % 20 != 0) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text('${value.toInt()}%', style: style),
                  );
                },
              ),
            ),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: Color(0x1FFFFFFF), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
