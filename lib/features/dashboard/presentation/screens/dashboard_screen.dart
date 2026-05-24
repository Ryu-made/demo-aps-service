import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../orders/domain/models/order.dart';
import '../../../orders/presentation/providers/order_list_provider.dart';
import '../../../resources/domain/models/equipment.dart';
import '../providers/clock_provider.dart';
import '../providers/equipment_status_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/kpi_card.dart';

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => const _DashboardContent();
}

// ---------------------------------------------------------------------------
// Dashboard main content
// ---------------------------------------------------------------------------

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _SectionHeader(),
          SizedBox(height: 24),
          _KpiRow(),
          SizedBox(height: 28),
          _BottomRow(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section header
// ---------------------------------------------------------------------------

class _SectionHeader extends ConsumerWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    final subtitle = ref
        .watch(clockProvider)
        .when(
          data: (dt) {
            final y = dt.year;
            final mo = dt.month.toString().padLeft(2, '0');
            final d = dt.day.toString().padLeft(2, '0');
            final h = dt.hour.toString().padLeft(2, '0');
            final mi = dt.minute.toString().padLeft(2, '0');
            final s = dt.second.toString().padLeft(2, '0');
            return '오늘의 생산 현황 · $y-$mo-$d $h:$mi:$s';
          },
          loading: () => '오늘의 생산 현황',
          error: (_, _) => '오늘의 생산 현황',
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dashboard',
          style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: tt.bodySmall?.copyWith(
            color: cs.onSurface.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// KPI row
// ---------------------------------------------------------------------------

class _KpiRow extends ConsumerWidget {
  const _KpiRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final async = ref.watch(dashboardKpisProvider);

    final icons = [
      Icons.assignment_outlined,
      Icons.play_circle_outline,
      Icons.warning_amber_outlined,
      Icons.speed_outlined,
    ];

    final iconColors = [
      cs.primary,
      const Color(0xFF4CAF50),
      cs.error,
      const Color(0xFF26C6DA),
    ];

    return async.when(
      loading: () => const SizedBox(
        height: 88,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SizedBox(
        height: 88,
        child: Center(
          child: Text('데이터를 불러올 수 없습니다: $e', style: TextStyle(color: cs.error)),
        ),
      ),
      data: (kpi) {
        final labels = ['오늘의 생산 오더', '진행 중인 작업', '지연 오더', '설비 가동률'];
        final values = [
          '${kpi.totalOrders}',
          '${kpi.inProgress}',
          '${kpi.delayed}',
          kpi.equipmentUtilization.toStringAsFixed(1),
        ];
        final units = ['건', '건', '건', '%'];
        final highlights = [false, false, true, false];

        return Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  icon: icons[i],
                  label: labels[i],
                  value: values[i],
                  unit: units[i],
                  iconColor: iconColors[i],
                  highlight: highlights[i],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom row: orders table + equipment status
// ---------------------------------------------------------------------------

class _BottomRow extends StatelessWidget {
  const _BottomRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 6, child: _OrdersTable()),
        SizedBox(width: 16),
        Expanded(flex: 4, child: _EquipmentStatusCard()),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Orders table
// ---------------------------------------------------------------------------

class _OrdersTable extends ConsumerWidget {
  const _OrdersTable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final async = ref.watch(orderListProvider);

    return Card(
      color: cs.surfaceContainerHigh,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '최근 오더 목록',
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            async.when(
              loading: () => const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SizedBox(
                height: 80,
                child: Center(
                  child: Text(
                    '데이터를 불러올 수 없습니다: $e',
                    style: TextStyle(color: cs.error),
                  ),
                ),
              ),
              data: (orders) {
                final recent = orders.take(5).toList();
                return Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(3),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(2),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: cs.outline.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                      children: ['오더번호', '품목', '수량', '상태']
                          .map(
                            (h) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                h,
                                style: tt.bodySmall?.copyWith(
                                  color: cs.onSurface.withValues(alpha: 0.5),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    ...recent.map((o) => _orderRow(context, o)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  TableRow _orderRow(BuildContext context, Order order) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            order.id,
            style: tt.bodySmall?.copyWith(
              color: cs.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            order.itemName,
            style: tt.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text('${order.quantity}개', style: tt.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: _OrderStatusBadge(order.status),
        ),
      ],
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge(this.status);
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (status) {
      OrderStatus.scheduled => (
        '예정',
        const Color(0xFF90CAF9),
        const Color(0xFF1565C0).withValues(alpha: 0.25),
      ),
      OrderStatus.inProgress => (
        '진행',
        const Color(0xFFA5D6A7),
        const Color(0xFF2E7D32).withValues(alpha: 0.25),
      ),
      OrderStatus.completed => (
        '완료',
        const Color(0xFF80CBC4),
        const Color(0xFF00695C).withValues(alpha: 0.25),
      ),
      OrderStatus.delayed => (
        '지연',
        const Color(0xFFEF9A9A),
        const Color(0xFFC62828).withValues(alpha: 0.25),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Equipment status card
// ---------------------------------------------------------------------------

class _EquipmentStatusCard extends ConsumerWidget {
  const _EquipmentStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final equipmentStatusAsync = ref.watch(equipmentStatusProvider);

    return Card(
      color: cs.surfaceContainerHigh,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '설비별 가동 현황',
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            equipmentStatusAsync.when(
              loading: () => const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SizedBox(
                height: 80,
                child: Center(
                  child: Text(
                    '데이터를 불러올 수 없습니다: $e',
                    style: TextStyle(color: cs.error),
                  ),
                ),
              ),
              data: (equipments) => Column(
                children: equipments.map((e) => _EquipmentRow(equipment: e)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EquipmentRow extends StatelessWidget {
  const _EquipmentRow({required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final (label, color, icon) = switch (equipment.status) {
      EquipmentStatus.running => ('가동중', const Color(0xFF4CAF50), Icons.circle),
      EquipmentStatus.stopped => ('정지', const Color(0xFF9E9E9E), Icons.circle),
      EquipmentStatus.maintenance => (
        '점검',
        const Color(0xFFFF9800),
        Icons.circle,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.precision_manufacturing_outlined, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(equipment.name, style: tt.bodyMedium)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 10, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: tt.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
