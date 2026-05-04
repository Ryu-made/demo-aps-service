import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/reports_summary.dart';
import '../providers/reports_provider.dart';

class DailyOrdersChart extends ConsumerWidget {
  const DailyOrdersChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final async = ref.watch(reportsSummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('일별 생산 추이', style: tt.titleMedium),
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
              _Chart(data: summary.dailyOrders, labelStyle: tt.bodySmall),
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.data, required this.labelStyle});

  final List<DailyOrders> data;
  final TextStyle? labelStyle;

  static const _blue = Color(0xFF1E88E5);

  @override
  Widget build(BuildContext context) {
    final style = labelStyle?.copyWith(color: Colors.white70);
    final maxX = (data.length - 1).toDouble();
    final maxY = data.isEmpty
        ? 10.0
        : data.map((d) => d.count.toDouble()).reduce((a, b) => a > b ? a : b) *
            1.2;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          minX: 0,
          maxX: maxX,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                data.length,
                (i) => FlSpot(i.toDouble(), data[i].count.toDouble()),
              ),
              isCurved: true,
              color: _blue,
              barWidth: 2,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0x261E88E5),
              ),
            ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final i = value.round();
                  if ((value - i).abs() > 0.01 || i < 0 || i >= data.length) {
                    return const SizedBox.shrink();
                  }
                  final parts = data[i].date.split('-');
                  final label = parts.length >= 3
                      ? '${parts[1]}/${parts[2]}'
                      : data[i].date;
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(label, style: style),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 5,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value % 5 != 0 || value == 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text('${value.toInt()}', style: style),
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
            horizontalInterval: 5,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: Color(0x1FFFFFFF), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
