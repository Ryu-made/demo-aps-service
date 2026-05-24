import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/models/schedule_entry.dart';

class ScheduleRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<ScheduleEntry>> getAll({String? equipmentId}) async {
    try {
      final res = await _dio.get(
        '/schedule',
        queryParameters: equipmentId != null
            ? {'equipment_id': equipmentId}
            : null,
      );
      return (res.data as List)
          .cast<Map<String, dynamic>>()
          .map(ScheduleEntry.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ScheduleEntry> getById(String id) async {
    try {
      final res = await _dio.get('/schedule/$id');
      return ScheduleEntry.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ScheduleEntry> create(ScheduleEntryCreate c) async {
    try {
      final res = await _dio.post('/schedule', data: c.toJson());
      return ScheduleEntry.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ScheduleEntry> update(ScheduleEntry e) async {
    try {
      final res = await _dio.put('/schedule/${e.id}', data: e.toJson());
      return ScheduleEntry.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/schedule/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
