import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/schedule_repository.dart';
import '../../domain/models/schedule_entry.dart';
import '../../../../core/network/websocket_service.dart';

part 'schedule_provider.g.dart';

@riverpod
class ScheduleNotifier extends _$ScheduleNotifier {
  final _repo = ScheduleRepository();

  @override
  Future<List<ScheduleEntry>> build() async {
    _setSubscriptionWebSocket();
    return _repo.getAll();
  }

  // 웹소캣 설정!
  void _setSubscriptionWebSocket() {
    final subscription = WebSocketService.instance.stream.listen((msg) {
      final type = msg['type'] as String?;
      final data = msg['data'] as Map<String, dynamic>?;
      if (type == null || data == null) return;

      final current = state.asData?.value ?? [];

      switch (type) {
        case 'schedule_created':
          final created = ScheduleEntry.fromJson(data);
          state = AsyncData([...current, created]);
        case 'schedule_updated':
          final updated = ScheduleEntry.fromJson(data);
          state = AsyncData(
            current.map((e) => e.id == updated.id ? updated : e).toList(),
          );
        case 'schedule_deleted':
          final deletedId = data['id'] as String;
          state = AsyncData(current.where((e) => e.id != deletedId).toList());
      }
    });

    ref.onDispose(subscription.cancel);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> addEntry(ScheduleEntryCreate entry) async {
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
