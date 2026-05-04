import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/models/dashboard_kpi.dart';

part 'dashboard_provider.g.dart';

@riverpod
Future<DashboardKpi> dashboardKpis(Ref ref) => DashboardRepository().getKpi();
