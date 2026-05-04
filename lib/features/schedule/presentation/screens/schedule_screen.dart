import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/schedule_provider.dart';
import '../widgets/gantt_painter.dart';
import '../../../resources/presentation/providers/equipment_list_provider.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(scheduleProvider);
    final equipments = ref.watch(equipmentListProvider).asData?.value ?? [];
    final today = DateTime.now();

    final dateStr =
        '${today.year}년 ${today.month.toString().padLeft(2, '0')}월 '
        '${today.day.toString().padLeft(2, '0')}일';

    final canvasWidth = 24 * kHourWidth;
    final canvasHeight = kTimeAxisHeight + equipments.length * kRowHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            children: [
              Text('생산 일정', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(width: 16),
              Text(
                dateStr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () =>
                    ref.read(scheduleProvider.notifier).refresh(),
              ),
            ],
          ),
        ),
        Expanded(
          child: scheduleAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text(
                '일정을 불러오지 못했습니다.\n$e',
                textAlign: TextAlign.center,
              ),
            ),
            data: (entries) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: kTimeAxisHeight),
                      ...equipments.map(
                        (eq) => SizedBox(
                          height: kRowHeight,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                eq.name,
                                style: Theme.of(context).textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, color: Theme.of(context).dividerColor),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: CustomPaint(
                      size: Size(canvasWidth, canvasHeight),
                      painter: GanttPainter(
                        entries: entries,
                        equipments: equipments,
                        date: today,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
