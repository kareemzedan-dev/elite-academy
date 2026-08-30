import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:elite_academy/features/catalog/data/models/banner_model.dart';
import 'package:elite_academy/features/catalog/data/models/category_model.dart';
import 'package:elite_academy/features/catalog/data/models/course_detail_model.dart';
import 'package:elite_academy/features/catalog/data/models/course_model.dart';
import 'package:elite_academy/features/catalog/data/models/course_reviews_model.dart';

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  CatalogRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _client.get(ApiConstants.guestCategories);
    final list = ApiClient.dataAsList(response);
    for (final item in list) {
      if (item is Map) {
        debugPrint(
          '[CategoryIconDebug] API raw category id=${item['_id'] ?? item['id']} '
          'icon=${item['icon']} iconType=${item['iconType']} '
          'iconUrl=${item['iconUrl']} image=${item['image']}',
        );
      }
    }
    return list
        .whereType<Map>()
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<List<CourseModel>> getCourses({
    String section = 'all',
    String? categoryId,
    int? limit,
    int? page,
  }) async {
    final response = await _client.get(
      ApiConstants.guestCourses,
      queryParameters: {
        'section': section,
        if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
        if (limit != null) 'limit': limit,
        if (page != null) 'page': page,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final items = data['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map((e) => CourseModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<int> getCoursesTotal({
    String section = 'all',
    String? categoryId,
  }) async {
    final response = await _client.get(
      ApiConstants.guestCourses,
      queryParameters: {
        'section': section,
        if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
        'limit': 1,
        'page': 1,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final pagination = data['pagination'];
    if (pagination is Map) {
      final total = pagination['total'];
      if (total is int) return total;
      if (total is num) return total.toInt();
      return int.tryParse(total?.toString() ?? '') ?? 0;
    }
    final items = data['items'];
    return items is List ? items.length : 0;
  }

  @override
  Future<CourseDetailModel> getCourseById(String id) async {
    final response = await _client.get(ApiConstants.guestCourseById(id));
    final data = ApiClient.dataAsMap(response);
    if (data == null) {
      throw ApiException(
        UnknownFailure(message: 'Invalid course detail response'),
      );
    }
    return CourseDetailModel.fromJson(data);
  }

  @override
  Future<CourseReviewsModel> getCourseReviews(String courseId) async {
    final response =
        await _client.get(ApiConstants.guestCourseReviews(courseId));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return CourseReviewsModel.fromJson(data);
  }

  @override
  Future<List<BannerModel>> getBanners() async {
    final response = await _client.get(ApiConstants.guestBanners);
    final list = ApiClient.dataAsList(response);
    return list
        .whereType<Map>()
        .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
