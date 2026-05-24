import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/reports_repository.dart';
import '../../domain/models/reports_summary.dart';

part 'reports_provider.g.dart';

/// TIP: 함수 provider는 build() 없이 함수 자체로 리빌드 
@riverpod
Future<ReportsSummary> reportsSummary(Ref ref) async {
  /// TODO: 반복 타이머 30분 - 구독 위젯 재실행
  var timer = Timer.periodic(
    const Duration(minutes: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ReportsRepository().getSummary();
}
