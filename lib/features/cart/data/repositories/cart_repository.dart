import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';

class CartRepository {
  final DioClient _dioClient;

  CartRepository({required DioClient dioClient}) : _dioClient = dioClient;

  Future<Map<String, dynamic>> validateCart(
      List<Map<String, dynamic>> cartItems) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.validateCart,
        data: {'items': cartItems},
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to validate cart: $e');
    }
  }
}
