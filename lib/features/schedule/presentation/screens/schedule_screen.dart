import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/schedule_provider.dart';
import '../widgets/gantt_painter.dart';
import '../widgets/schedule_dialog.dart';
import '../../domain/models/schedule_entry.dart';
import '../../data/schedule_repository.dart';
import '../../../orders/presentation/providers/order_list_provider.dart';
import '../../../resources/domain/models/equipment.dart';
import '../../../resources/presentation/providers/equipment_list_provider.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(scheduleProvider);
    final equipments = ref.watch(equipmentListProvider).asData?.value ?? [];
    final orders = ref.watch(orderListProvider).asData?.value ?? [];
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
                tooltip: '스케줄 추가',
                icon: const Icon(Icons.add),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => ScheduleDialog(
                    equipments: equipments,
                    orders: orders, // TODO: orderListProvider에서 가져오기
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.read(scheduleProvider.notifier).refresh(),
              ),
            ],
          ),
        ),
        Expanded(
          child: scheduleAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text('일정을 불러오지 못했습니다.\n$e', textAlign: TextAlign.center),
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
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
                    child: GestureDetector(
                      onTapUp: (details) {
                        final entry = _hitTestEntry(
                          details.localPosition,
                          entries,
                          equipments,
                        );
                        if (entry != null && context.mounted) {
                          _showEntryDetail(context, entry, equipments);
                        }
                      },
                      onLongPress: () {
                        // TODO: 스케줄 수정
                      },
                      //onTapMove: (details) {
                      //  debugPrint('$details');
                      //},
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
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

ScheduleEntry? _hitTestEntry(
  Offset local,
  List<ScheduleEntry> entries,
  List<Equipment> equipments,
) {
  if (local.dy < kTimeAxisHeight) return null;
  final rowIndex = ((local.dy - kTimeAxisHeight) / kRowHeight).floor();
  if (rowIndex < 0 || rowIndex >= equipments.length) return null;

  final equipment = equipments[rowIndex];
  final tapMin = local.dx.toInt();

  for (final entry in entries) {
    if (entry.equipmentId != equipment.id) continue;
    final startMin = entry.startTime.hour * 60 + entry.startTime.minute;
    final endMin = entry.endTime.hour * 60 + entry.endTime.minute;
    if (tapMin >= startMin && tapMin <= endMin) return entry;
  }
  return null;
}

/// 상세 다이얼로그 열기
void _showEntryDetail(
  BuildContext context,
  ScheduleEntry entry,
  List<Equipment> equipments,
) {
  final eq = equipments.firstWhere((e) => e.id == entry.equipmentId);
  String fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  showDialog<void>(
    context: context,
    // Hint: `dialogContext`: 닫기 이벤트 정상 동작을 위해 다이얼로그 내부 context 필요
    builder: (dialogContext) => GestureDetector(
      onTap: () => Navigator.of(dialogContext).pop(),
      child: AlertDialog(
        title: Text(entry.orderId),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('품목: ${entry.itemName}'),
            Text('설비: ${eq.name}'),
            Text('시작: ${fmt(entry.startTime)}'),
            Text('종료: ${fmt(entry.endTime)}'),
          ],
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () {
              showDialog<void>(
                context: dialogContext,
                builder: (confirmContext) => AlertDialog(
                  title: const Text('일정 삭제'),
                  content: Text('${entry.orderId} 일정을 삭제하시겠습니까?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(confirmContext).pop(),
                      child: const Text('취소'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor:
                            Theme.of(confirmContext).colorScheme.error,
                      ),
                      onPressed: () {
                        // TODO: 삭제 로직
                        ScheduleRepository().delete(entry.id);
                        Navigator.of(confirmContext).pop();
                        Navigator.of(dialogContext).pop();
                      },
                      child: const Text('삭제'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    ),
  );
}
