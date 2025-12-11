import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/config/app_config.dart';

class HomeRepository {
  final DioClient _dioClient;

  HomeRepository({required DioClient dioClient}) : _dioClient = dioClient;

  Future<Map<String, dynamic>> getHomeData() async {
    try {
      // Real categories from backend
      final dio = _dioClient.dio;
      final Response response =
          await dio.get('${AppConfig.apiVersion}/catalog/categories');
      final List<dynamic> rawCategories = response.data as List<dynamic>;

      final categories = rawCategories
          .map((item) => item as Map<String, dynamic>)
          .map((item) => {
                'id': item['id']?.toString(),
                'name': item['name'] ?? '',
                // backend Category has no image; UI shows placeholder
                'image': null,
              })
          .toList();

      final mockData = {
        'categories': categories,
        'banners': [
          {
            'id': '1',
            'title': '20% Off on Groceries',
            'image': 'https://example.com/banner1.jpg'
          },
          {
            'id': '2',
            'title': 'Bulk Discounts Available',
            'image': 'https://example.com/banner2.jpg'
          },
        ],
        'frequentlyOrdered': [
          {
            'id': '1',
            'name': 'Rice 5kg',
            'price': 299.0,
            'image': 'https://example.com/rice.jpg',
            'categoryId': '1'
          },
          {
            'id': '2',
            'name': 'Milk 1L',
            'price': 55.0,
            'image': 'https://example.com/milk.jpg',
            'categoryId': '3'
          },
          {
            'id': '3',
            'name': 'Bread',
            'price': 35.0,
            'image': 'https://example.com/bread.jpg',
            'categoryId': '1'
          },
          {
            'id': '4',
            'name': 'Cooking Oil 1L',
            'price': 120.0,
            'image': 'https://example.com/oil.jpg',
            'categoryId': '1'
          },
        ],
      };

      return mockData;
    } catch (e) {
      throw Exception('Failed to load home data: $e');
    }
  }
}
