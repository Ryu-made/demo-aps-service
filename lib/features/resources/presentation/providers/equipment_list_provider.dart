import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/equipment_repository.dart';
import '../../domain/models/equipment.dart';
import '../../../../core/network/websocket_service.dart';

part 'equipment_list_provider.g.dart';

@riverpod
class EquipmentListNotifier extends _$EquipmentListNotifier {
  late final _repo = EquipmentRepository();

  @override
  // Future<List<Equipment>> build() => _repo.getAll();
  Future<List<Equipment>> build() async {
    _setSubscriptionSocket();
    return _repo.getAll();
  }

  Future<void> addEquipment(EquipmentCreate c) async {
    await _repo.create(c);
    ref.invalidateSelf();
    await future;
  }

  Future<void> updateEquipment(Equipment e) async {
    await _repo.update(e);
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteEquipment(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
    await future;
  }

  void _setSubscriptionSocket() {
    final subscription = WebSocketService.instance.stream.listen((msg) {
      final type = msg['type'] as String?;
      final data = msg['data'] as Map<String, dynamic>?;
      if (type == null || data == null) return;
      var current = state.asData?.value ?? [];

      // 구독 타입 결정하기
      switch (type) {
        case 'equipment_created':
          final created = Equipment.fromJson(data);
          state = AsyncData([...current, created]);
        case 'equipment_updated':
          final updated = Equipment.fromJson(data);
          state = AsyncData(
            current.map((e) => e.id == updated.id ? updated : e).toList(),
          );
        case 'equipment_deleted':
          final deletedId = data['id'];
          state = AsyncData(current.where((e) => e.id != deletedId).toList());
      }
    });

    ref.onDispose(subscription.cancel);
  }
}
