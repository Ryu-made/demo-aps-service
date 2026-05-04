import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/reports_repository.dart';
import '../../domain/models/reports_summary.dart';

part 'reports_provider.g.dart';

@riverpod
Future<ReportsSummary> reportsSummary(Ref ref) =>
    ReportsRepository().getSummary();
