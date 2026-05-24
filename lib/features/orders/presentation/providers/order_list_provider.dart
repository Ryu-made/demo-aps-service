import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/order_repository.dart';
import '../../domain/models/order.dart';
import '../../../../core/network/websocket_service.dart';

part 'order_list_provider.g.dart';

@riverpod
class OrderListNotifier extends _$OrderListNotifier {
  late final _repo = OrderRepository();

  @override
  // Future<List<Order>> build() => _repo.getAll();
  Future<List<Order>> build() async {
    _setSubscriptionWebSocket();
    return _repo.getAll();
  }

  // WebSocket 설정!
  void _setSubscriptionWebSocket() {
    // WebSocket 구독
    final subscription = WebSocketService.instance.stream.listen((msg) {
      if (msg['type'] == 'order_updated') {
        var updatedOrder = Order.fromJson(msg['data'] as Map<String, dynamic>);
        var currentOrders = state.asData?.value ?? [];
        state = AsyncData(
          currentOrders
              .map((o) => o.id == updatedOrder.id ? updatedOrder : o)
              .toList(),
        );
      }
    });

    // WebSocket 구독 해제
    ref.onDispose(subscription.cancel);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
