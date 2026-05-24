import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/models/equipment.dart';

class EquipmentRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<Equipment>> getAll() async {
    try {
      final res = await _dio.get('/equipment');
      return (res.data as List)
          .cast<Map<String, dynamic>>()
          .map(Equipment.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Equipment> getById(String id) async {
    try {
      final res = await _dio.get('/equipment/$id');
      return Equipment.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Equipment> create(EquipmentCreate c) async {
    try {
      final res = await _dio.post('/equipment', data: c.toJson());
      return Equipment.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Equipment> update(Equipment e) async {
    try {
      final res = await _dio.put('/equipment/${e.id}', data: e.toJson());
      return Equipment.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/equipment/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
