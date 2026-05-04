import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/models/reports_summary.dart';

class ReportsRepository {
  final _dio = ApiClient.instance.dio;

  Future<ReportsSummary> getSummary() async {
    try {
      final res = await _dio.get('/reports/summary');
      return ReportsSummary.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
