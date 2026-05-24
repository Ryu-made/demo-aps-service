import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/websocket_service.dart';
import '../../../resources/domain/models/equipment.dart';
import '../../../resources/presentation/providers/equipment_list_provider.dart';

part 'equipment_status_provider.g.dart';

@riverpod
Stream<List<Equipment>> equipmentStatus(Ref ref) async* {
  // main.dart:26으로 이동
  // WebSocketService.instance.connect();
  // ref.onDispose(WebSocketService.instance.disconnect);

  // var current = // 설비 현황 못 불러오는 원인 코드
  //     ref.read(equipmentListProvider).asData?.value ?? <Equipment>[];
  var current = await ref.read(equipmentListProvider.future); // 코드 수정
  yield current;

  // 웹소캣 설정!
  await for (final msg in WebSocketService.instance.stream) {
    var type = msg['type'];
    if (type == 'equipment_updated') {
      final updated = Equipment.fromJson(msg['data'] as Map<String, dynamic>);
      current = current.map((e) => e.id == updated.id ? updated : e).toList();
      yield current;
    }
  }
}
