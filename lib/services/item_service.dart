import 'package:dio/dio.dart';

import '../core/constants/api_config.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/api_response.dart';
import '../models/category.dart';
import '../models/item.dart';

class ItemService {
  final _client = ApiClient.instance;

  Future<({List<Item> items, PaginationMeta meta})> fetchItems({
    int? categoryId,
    String? search,
    String? city,
    double? latitude,
    double? longitude,
    double radius = 10,
    int page = 1,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/items',
      queryParameters: {
        if (categoryId != null) 'category_id': categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        if (city != null) 'city': city,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (latitude != null) 'radius': radius,
        'page': page,
      },
    );
    return _parseItemsResponse(response.data);
  }

  Future<Item> fetchItem(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/items/$id');
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    return _mapItem(data['item'] as Map<String, dynamic>);
  }

  Future<Item> createItem(Map<String, dynamic> payload) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/items',
      data: payload,
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message, errors: api.errors);
    final data = api.data as Map<String, dynamic>;
    return _mapItem(data['item'] as Map<String, dynamic>);
  }

  Future<void> uploadImages(int itemId, List<String> filePaths) async {
    final formData = FormData();
    for (final path in filePaths) {
      formData.files.add(
        MapEntry('images[]', await MultipartFile.fromFile(path)),
      );
    }
    await _client.upload('/items/$itemId/images', data: formData);
  }

  Future<List<Category>> fetchCategories() async {
    final response = await _client.get<Map<String, dynamic>>('/categories');
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data;
    final list = data is Map<String, dynamic>
        ? (data['categories'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [])
        : data as List<dynamic>? ?? [];
    return list
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Item mapItemPublic(Map<String, dynamic> json) => _mapItem(json);

  Item _mapItem(Map<String, dynamic> json) {
    final item = Item.fromJson(json);
    return Item(
      id: item.id,
      title: item.title,
      description: item.description,
      condition: item.condition,
      status: item.status,
      wantsDescription: item.wantsDescription,
      isOpenToOffers: item.isOpenToOffers,
      latitude: item.latitude,
      longitude: item.longitude,
      city: item.city,
      viewsCount: item.viewsCount,
      distance: item.distance,
      user: item.user,
      category: item.category,
      images: item.images
          .map(
            (img) => ItemImage(
              id: img.id,
              url: ApiConfig.resolveImageUrl(img.url),
              order: img.order,
              isPrimary: img.isPrimary,
            ),
          )
          .toList(),
      createdAt: item.createdAt,
    );
  }

  ({List<Item> items, PaginationMeta meta}) _parseItemsResponse(
    Map<String, dynamic>? json,
  ) {
    final api = ApiResponse.fromJson(json!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>)
        .map((e) => _mapItem(e as Map<String, dynamic>))
        .toList();
    final meta = PaginationMeta.fromJson(
      data['meta'] as Map<String, dynamic>? ?? {},
    );
    return (items: items, meta: meta);
  }
}
