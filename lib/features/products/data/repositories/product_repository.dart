import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';

class ProductRepository {
  final DioClient _dioClient;

  ProductRepository({required DioClient dioClient}) : _dioClient = dioClient;

  Future<List<Map<String, dynamic>>> getProducts({
    String? categoryId,
    String? subcategoryId,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getProducts,
        queryParameters: {
          if (categoryId != null) 'category': categoryId,
          if (subcategoryId != null) 'subcategory': subcategoryId,
        },
      );
      return List<Map<String, dynamic>>.from(response.data['products'] ?? []);
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Map<String, dynamic>> getProductDetails(String productId) async {
    try {
      final response =
          await _dioClient.get('${ApiEndpoints.getProducts}/$productId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load product details: $e');
    }
  }

  Future<List<Map<String, dynamic>>> searchProducts(String query) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getProducts,
        queryParameters: {'search': query},
      );
      return List<Map<String, dynamic>>.from(response.data['products'] ?? []);
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }
}
