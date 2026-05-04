import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/models/dashboard_kpi.dart';

class DashboardRepository {
  final _dio = ApiClient.instance.dio;

  Future<DashboardKpi> getKpi() async {
    try {
      final res = await _dio.get('/dashboard/kpi');
      return DashboardKpi.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
