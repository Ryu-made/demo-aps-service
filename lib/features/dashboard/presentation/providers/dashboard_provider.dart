import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/models/dashboard_kpi.dart';
import '../../../../core/network/websocket_service.dart';

part 'dashboard_provider.g.dart';

const _updatedTypes = ['order_updated', 'equipment_updated'];

@riverpod
Future<DashboardKpi> dashboardKpis(Ref ref) async {
  final subscription = WebSocketService.instance.stream.listen((msg) {
    if (msg['type'] != null && _updatedTypes.contains(msg['type'] as String)) {
      ref.invalidateSelf(); 
    }
  });
  ref.onDispose(subscription.cancel); 
  return DashboardRepository().getKpi();
}
