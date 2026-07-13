import '../core/utils/json_parsers.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.parentId,
  });

  final int id;
  final String name;
  final String slug;
  final String? icon;
  final int? parentId;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: parseInt(json['id']) ?? 0,
      name: json['name'] as String,
      slug: json['slug'] as String,
      icon: json['icon'] as String?,
      parentId: parseInt(json['parent_id']),
    );
  }
}
