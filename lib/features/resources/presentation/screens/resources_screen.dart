import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/equipment.dart';
import '../providers/equipment_list_provider.dart';
import '../widgets/equipment_dialog.dart';

class ResourcesScreen extends ConsumerWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEquipments = ref.watch(equipmentListProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(ref: ref),
          const SizedBox(height: 24),
          asyncEquipments.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('오류: $e')),
            data: (list) => _EquipmentTable(equipments: list, ref: ref),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('설비 관리', style: Theme.of(context).textTheme.headlineSmall),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: () async {
            final result = await showDialog<EquipmentCreate>(
              context: context,
              builder: (_) => EquipmentDialog(
                existingEquipments:
                    ref.read(equipmentListProvider).asData?.value ?? [],
              ),
            );
            if (result != null) {
              ref.read(equipmentListProvider.notifier).addEquipment(result);
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('설비 추가'),
        ),
      ],
    );
  }
}

class _EquipmentTable extends StatelessWidget {
  const _EquipmentTable({required this.equipments, required this.ref});
  final List<Equipment> equipments;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('설비명')),
                DataColumn(label: Text('종류')),
                DataColumn(label: Text('상태')),
                DataColumn(label: Text('액션')),
              ],
              rows: [
                for (final e in equipments)
                  DataRow(
                    cells: [
                      DataCell(Text(e.name)),
                      DataCell(Text(e.category)),
                      DataCell(_StatusBadge(status: e.status)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () async {
                                final result = await showDialog<Equipment>(
                                  context: context,
                                  builder: (_) => EquipmentDialog(
                                    equipment: e,
                                    existingEquipments:
                                        ref.read(equipmentListProvider).asData?.value ?? [],
                                  ),
                                );
                                if (result != null) {
                                  ref
                                      .read(equipmentListProvider.notifier)
                                      .updateEquipment(result);
                                }
                              },
                              child: const Text('수정'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _confirmDelete(context, e.id, e.name),
                              style: TextButton.styleFrom(
                                foregroundColor: Theme.of(
                                  context,
                                ).colorScheme.error,
                              ),
                              child: const Text('삭제'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('설비 삭제'),
        content: Text('"$name"을(를) 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(equipmentListProvider.notifier).deleteEquipment(id);
    }
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final EquipmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      EquipmentStatus.running => ('가동중', Colors.green),
      EquipmentStatus.stopped => ('정지', Colors.red),
      EquipmentStatus.maintenance => ('점검', Colors.orange),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
