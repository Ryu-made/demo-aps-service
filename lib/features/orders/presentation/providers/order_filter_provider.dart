import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/order.dart';
import 'order_list_provider.dart';

part 'order_filter_provider.g.dart';

enum OrderFilter { all, scheduled, inProgress, completed, delayed }

@riverpod
class OrderFilterNotifier extends _$OrderFilterNotifier {
  @override
  OrderFilter build() => OrderFilter.all;

  void setFilter(OrderFilter filter) => state = filter;
}

@riverpod
Future<List<Order>> filteredOrders(Ref ref) async {
  final filter = ref.watch(orderFilterProvider);
  final orders = await ref.watch(orderListProvider.future);

  if (filter == OrderFilter.all) return orders;

  /*
  final targetStatus = switch (filter) {
    OrderFilter.scheduled => OrderStatus.scheduled,
    OrderFilter.inProgress => OrderStatus.inProgress,
    OrderFilter.completed => OrderStatus.completed,
    OrderFilter.delayed => OrderStatus.delayed,
    _ => throw StateError('unreachable'),
  };
  */
  final targetStatus = OrderStatus.values.byName(filter.name);
  

  return orders.where((o) => o.status == targetStatus).toList();
}
