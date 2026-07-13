import '../core/constants/api_config.dart';
import '../core/utils/json_parsers.dart';

class User {
  const User({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.avatarUrl,
    this.city,
    this.latitude,
    this.longitude,
    this.reputationScore = 0,
    this.isBanned = false,
    this.followersCount = 0,
    this.followingCount = 0,
    this.itemsCount = 0,
    this.isFollowing,
    this.createdAt,
  });

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? city;
  final double? latitude;
  final double? longitude;
  final double reputationScore;
  final bool isBanned;
  final int followersCount;
  final int followingCount;
  final int itemsCount;
  final bool? isFollowing;
  final DateTime? createdAt;

  factory User.fromJson(Map<String, dynamic> json) {
    final rawAvatar = json['avatar_url'] as String?;
    return User(
      id: parseInt(json['id']) ?? 0,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: rawAvatar == null || rawAvatar.isEmpty
          ? null
          : ApiConfig.resolveImageUrl(rawAvatar),
      city: json['city'] as String?,
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      reputationScore: parseDouble(json['reputation_score']) ?? 0,
      isBanned: parseBool(json['is_banned']) ?? false,
      followersCount: parseInt(json['followers_count']) ?? 0,
      followingCount: parseInt(json['following_count']) ?? 0,
      itemsCount: parseInt(json['items_count']) ?? 0,
      isFollowing: parseBool(json['is_following']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? city,
    double? latitude,
    double? longitude,
    double? reputationScore,
    bool? isBanned,
    int? followersCount,
    int? followingCount,
    int? itemsCount,
    bool? isFollowing,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      reputationScore: reputationScore ?? this.reputationScore,
      isBanned: isBanned ?? this.isBanned,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      itemsCount: itemsCount ?? this.itemsCount,
      isFollowing: isFollowing ?? this.isFollowing,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
