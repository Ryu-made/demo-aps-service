import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/equipment_repository.dart';
import '../../domain/models/equipment.dart';

part 'equipment_list_provider.g.dart';

@riverpod
class EquipmentListNotifier extends _$EquipmentListNotifier {
  late final _repo = EquipmentRepository();

  @override
  Future<List<Equipment>> build() => _repo.getAll();

  Future<void> addEquipment(Equipment e) async {
    await _repo.create(e);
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
}
