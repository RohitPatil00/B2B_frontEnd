import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';

class CategoryRepository {
  final Dio _dio;

  CategoryRepository({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.baseUrl));

  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await _dio.get('/catalog/categories');
    final data = response.data as List<dynamic>;

    return data
        .map((item) => item as Map<String, dynamic>)
        .map((item) => {
              'id': item['id']?.toString(),
              'name': item['name'] ?? '',
              // backend Category doesnt have image; UI will show placeholder
              'image': null,
            })
        .toList();
  }
}
