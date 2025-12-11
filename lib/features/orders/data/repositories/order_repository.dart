import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';

class OrderRepository {
  final DioClient _dioClient;

  OrderRepository({required DioClient dioClient}) : _dioClient = dioClient;

  Future<Map<String, dynamic>> createOrder({
    required String userId,
    required List<Map<String, dynamic>> items,
    required String deliveryAddress,
    required String paymentMethod,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createOrder,
        data: {
          'user_id': userId,
          'items': items,
          'delivery_address': deliveryAddress,
          'payment_method': paymentMethod,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserOrders(String userId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getUserOrders.replaceAll('{id}', userId),
      );
      return List<Map<String, dynamic>>.from(response.data['orders'] ?? []);
    } catch (e) {
      throw Exception('Failed to load user orders: $e');
    }
  }

  Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getOrderDetails.replaceAll('{id}', orderId),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to load order details: $e');
    }
  }

  Future<Map<String, dynamic>> trackOrder(String orderId) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.getOrderDetails.replaceAll('{id}', orderId)}/track',
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to track order: $e');
    }
  }
}
