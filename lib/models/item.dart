import '../core/utils/json_parsers.dart';
import 'category.dart';
import 'user.dart';

class ItemImage {
  const ItemImage({
    required this.id,
    required this.url,
    this.order = 0,
    this.isPrimary = false,
  });

  final int id;
  final String url;
  final int order;
  final bool isPrimary;

  factory ItemImage.fromJson(Map<String, dynamic> json) {
    return ItemImage(
      id: parseInt(json['id']) ?? 0,
      url: json['url'] as String? ?? json['image_path'] as String? ?? '',
      order: parseInt(json['order']) ?? 0,
      isPrimary: parseBool(json['is_primary']) ?? false,
    );
  }
}

class Item {
  const Item({
    required this.id,
    required this.title,
    required this.description,
    required this.condition,
    required this.status,
    this.wantsDescription,
    this.isOpenToOffers = false,
    this.latitude,
    this.longitude,
    this.city,
    this.viewsCount = 0,
    this.distance,
    this.user,
    this.category,
    this.images = const [],
    this.createdAt,
  });

  final int id;
  final String title;
  final String description;
  final String condition;
  final String status;
  final String? wantsDescription;
  final bool isOpenToOffers;
  final double? latitude;
  final double? longitude;
  final String? city;
  final int viewsCount;
  final double? distance;
  final User? user;
  final Category? category;
  final List<ItemImage> images;
  final DateTime? createdAt;

  String get primaryImageUrl {
    if (images.isEmpty) return '';
    final primary = images.where((i) => i.isPrimary).firstOrNull;
    return primary?.url ?? images.first.url;
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: parseInt(json['id']) ?? 0,
      title: json['title'] as String,
      description: json['description'] as String,
      condition: json['condition'] as String? ?? 'usado',
      status: json['status'] as String? ?? 'disponible',
      wantsDescription: json['wants_description'] as String?,
      isOpenToOffers: parseBool(json['is_open_to_offers']) ?? false,
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      city: json['city'] as String?,
      viewsCount: parseInt(json['views_count']) ?? 0,
      distance: parseDouble(json['distance']),
      user: json['user'] != null
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      category: json['category'] != null
          ? Category.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => ItemImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    return iterator.current;
  }
}
