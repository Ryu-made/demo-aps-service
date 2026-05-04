import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/order.dart';
import '../providers/order_filter_provider.dart';
import '../providers/order_list_provider.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '오더 관리',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: () =>
                    ref.read(orderListProvider.notifier).refresh(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _FilterRow(),
          const SizedBox(height: 24),
          Expanded(child: _OrderTable()),
        ],
      ),
    );
  }
}

class _FilterRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(orderFilterProvider);

    const filters = [
      (label: '전체', value: OrderFilter.all),
      (label: '예정', value: OrderFilter.scheduled),
      (label: '진행중', value: OrderFilter.inProgress),
      (label: '완료', value: OrderFilter.completed),
      (label: '지연', value: OrderFilter.delayed),
    ];

    return Wrap(
      spacing: 8,
      children: [
        for (final f in filters)
          _FilterButton(
            label: f.label,
            selected: current == f.value,
            onPressed: () => ref.read(orderFilterProvider.notifier).setFilter(
              f.value,
            ),
          ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return FilledButton(onPressed: onPressed, child: Text(label));
    }
    return OutlinedButton(onPressed: onPressed, child: Text(label));
  }
}

class _OrderTable extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final async = ref.watch(filteredOrdersProvider);

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('데이터를 불러올 수 없습니다: $e', style: TextStyle(color: cs.error)),
      ),
      data: (orders) => Card(
        color: cs.surfaceContainerHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: cs.outline.withValues(alpha: 0.15)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '오더 목록',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              DataTable(
                headingRowColor: WidgetStatePropertyAll(
                  cs.surfaceContainerHighest,
                ),
                columns: const [
                  DataColumn(label: Text('오더번호')),
                  DataColumn(label: Text('품목')),
                  DataColumn(label: Text('수량'), numeric: true),
                  DataColumn(label: Text('상태')),
                ],
                rows: [
                  for (final o in orders)
                    DataRow(cells: [
                      DataCell(Text(
                        o.id,
                        style: TextStyle(
                          color: cs.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      DataCell(Text(o.itemName)),
                      DataCell(Text('${o.quantity}개')),
                      DataCell(_StatusBadge(o.status)),
                    ]),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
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
          '진행중',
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
