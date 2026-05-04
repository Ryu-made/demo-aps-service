import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/models/order.dart';

class OrderRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<Order>> getAll({String? status}) async {
    try {
      final res = await _dio.get(
        '/orders',
        queryParameters: status != null ? {'status': status} : null,
      );
      return (res.data as List)
          .cast<Map<String, dynamic>>()
          .map(Order.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Order> getById(String id) async {
    try {
      final res = await _dio.get('/orders/$id');
      return Order.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Order> create(Order o) async {
    try {
      final res = await _dio.post('/orders', data: o.toJson());
      return Order.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Order> update(Order o) async {
    try {
      final res = await _dio.put('/orders/${o.id}', data: o.toJson());
      return Order.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/orders/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
