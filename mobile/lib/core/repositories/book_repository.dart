import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/book_model.dart';

class BookRepository {
  final Dio _dio = AppConfig.dio;

  Future<List<BookCategory>> getCategories() async {
    try {
      final data = AppConfig.unwrapData(await _dio.get('/api/loai'));
      return (data as List<dynamic>)
          .map((e) => BookCategory.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Không tải được danh mục');
    }
  }

  Future<List<BookModel>> getBooks({String? maLoai, String? search}) async {
    final cleanLoai = maLoai?.trim() ?? '';
    final cleanSearch = search?.trim() ?? '';
    final query = <String, dynamic>{
      if (cleanLoai.isNotEmpty) 'maLoai': cleanLoai,
      if (cleanSearch.isNotEmpty) 'search': cleanSearch,
    };

    try {
      final data = AppConfig.unwrapData(
        await _dio.get(
          '/api/sach',
          queryParameters: query.isEmpty ? null : query,
        ),
      );
      return (data as List<dynamic>)
          .map((e) => BookModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Không tải được danh sách sách');
    }
  }
}
