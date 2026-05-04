import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/schedule_repository.dart';
import '../../domain/models/schedule_entry.dart';

part 'schedule_provider.g.dart';

@riverpod
class ScheduleNotifier extends _$ScheduleNotifier {
  final _repo = ScheduleRepository();

  @override
  Future<List<ScheduleEntry>> build() => _repo.getAll();

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> addEntry(ScheduleEntry entry) async {
    await _repo.create(entry);
    ref.invalidateSelf();
    await future;
  }

  Future<void> updateEntry(ScheduleEntry entry) async {
    await _repo.update(entry);
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
    await future;
  }
}
