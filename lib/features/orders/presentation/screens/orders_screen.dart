import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/order.dart';
import '../providers/order_filter_provider.dart';
import '../providers/order_list_provider.dart';
import '../../data/order_repository.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: 소캣 리스너 provider 구독 로직 추가
    // ref.watch(orderWebSocketListenerProvider);
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('오더 관리', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.read(orderListProvider.notifier).refresh(),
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
            onPressed: () =>
                ref.read(orderFilterProvider.notifier).setFilter(f.value),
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
    final asyncFilter = ref.watch(filteredOrdersProvider);
    // TEST:
    // ref.watch(orderWebSocketListenerProvider);

    return asyncFilter.when(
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
                    DataRow(
                      cells: [
                        DataCell(
                          Text(
                            o.id,
                            style: TextStyle(
                              color: cs.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        DataCell(Text(o.itemName)),
                        DataCell(Text('${o.quantity}개')),
                        DataCell(_StatusBadge(o)),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /*
  Future<void> Function(OrderStatus) funcOnSelectedStatus(Order order) {
    return (OrderStatus newStatus) async {
      if (newStatus == order.status /* || !mounted */) return;

      /// TODO:
      debugPrint('new status selected: $newStatus');
      var newOrder = order.copyWith(status: newStatus);
      await _repo.update(newOrder);
      // setState(() {
      //  order = newOrder;
      // });
    };
  }
  */
}

// TODO: 기본 텍스트에서 드롭다운 메뉴로 바꾸기
class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.order);
  final Order order;

  /*
  @override
  State<_StatusBadge> createState() => _StatusBadgeState();
}

class _StatusBadgeState extends State<_StatusBadge> {
  late Order order = widget.order;
*/
  @override
  Widget build(BuildContext context) {
    ({String label, Color fg, Color bg}) component(OrderStatus currentStatus) =>
        /*final (label, fg, bg) =*/ switch (currentStatus) {
          OrderStatus.scheduled => (
            label: '예정',
            fg: const Color(0xFF90CAF9),
            bg: const Color(0xFF1565C0).withValues(alpha: 0.25),
          ),
          OrderStatus.inProgress => (
            label: '진행중',
            fg: const Color(0xFFA5D6A7),
            bg: const Color(0xFF2E7D32).withValues(alpha: 0.25),
          ),
          OrderStatus.completed => (
            label: '완료',
            fg: const Color(0xFF80CBC4),
            bg: const Color(0xFF00695C).withValues(alpha: 0.25),
          ),
          OrderStatus.delayed => (
            label: '지연',
            fg: const Color(0xFFEF9A9A),
            bg: const Color(0xFFC62828).withValues(alpha: 0.25),
          ),
        };
    var status = order.status;
    var menuItems = [
      ...OrderStatus.values.map(
        (s) => PopupMenuItem(value: s, child: Text(component(s).label)),
      ),
    ];

    var (label: label, bg: bg, fg: fg) = component(status);

    return PopupMenuButton<OrderStatus>(
      initialValue: status,
      itemBuilder: (_) => menuItems,

      // TODO: 낙관적 업데이트 적용 시
      //onSelected: (newStatus) async {
      //  // 1. 즉시 로컬 반영
      //  ref.read(orderListProvider.notifier).updateLocal(
      //    order.copyWith(status: newStatus),
      //  );

      //  try {
      //    // 2. API 호출
      //    await OrderRepository().update(order.copyWith(status: newStatus));
      //  } catch (e) {
      //    // 3. 실패 시 되돌리기
      //    ref.read(orderListProvider.notifier).updateLocal(order);
      //  }
      //},
      onSelected: (OrderStatus newStatus) async {
        if (newStatus == order.status /* || !mounted */ ) return;
        var repo = OrderRepository();

        // TODO:
        debugPrint('new status selected: $newStatus');
        var newOrder = order.copyWith(status: newStatus);

        // setState(() {
        //  order = newOrder;
        // });

        await repo.update(newOrder);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );

    /*
    final menuItems = [
      ...OrderStatus.values.map(
        (s) => DropdownMenuItem(value: s, child: Text(component(s).label)),
      ),
    ];
    // 드롭다운 버튼: 오더 상태 선택하기
    return DropdownButton<OrderStatus>(
      value: status,
      items: menuItems,
       onChanged: (newStatus) {
        if (newStatus == null) return;

        /// TODO:
        debugPrint('new status selected: $newStatus');
        setState(() {
          status = newStatus;
        });
     },
    );
    */
  }
}
