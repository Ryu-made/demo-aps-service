import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/order_repository.dart';
import '../../domain/models/order.dart';

part 'order_list_provider.g.dart';

@riverpod
class OrderListNotifier extends _$OrderListNotifier {
  late final _repo = OrderRepository();

  @override
  Future<List<Order>> build() => _repo.getAll();

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
