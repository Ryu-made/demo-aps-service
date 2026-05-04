import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/reports_provider.dart';

class OrderStatusChart extends ConsumerWidget {
  const OrderStatusChart({super.key});

  static const _blue = Color(0xFF1E88E5);
  static const _orange = Color(0xFFFB8C00);
  static const _green = Color(0xFF43A047);
  static const _red = Color(0xFFE53935);

  static const _statusMeta = [
    ('scheduled', '예정', _blue),
    ('inProgress', '진행중', _orange),
    ('completed', '완료', _green),
    ('delayed', '지연', _red),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final async = ref.watch(reportsSummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('오더 현황', style: tt.titleMedium),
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
          data: (summary) {
            final dist = summary.orderStatusDistribution;
            final counts = _statusMeta
                .map((m) => dist[m.$1] ?? 0)
                .toList();
            final total = counts.fold(0, (a, b) => a + b);

            return Column(
              children: [
                SizedBox(
                  height: 220,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          centerSpaceRadius: 55,
                          sectionsSpace: 2,
                          sections: List.generate(_statusMeta.length, (i) {
                            return PieChartSectionData(
                              value: counts[i].toDouble(),
                              color: _statusMeta[i].$3,
                              radius: 50,
                              showTitle: false,
                            );
                          }),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$total',
                              style: tt.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text('건', style: tt.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: List.generate(_statusMeta.length, (i) {
                    return _LegendItem(
                      color: _statusMeta[i].$3,
                      label: _statusMeta[i].$2,
                      count: counts[i],
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem(
      {required this.color, required this.label, required this.count});

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text('$label $count건', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
