import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/api_response.dart';
import '../models/item.dart';
import '../models/user.dart';
import 'item_service.dart';

class UserProfileResult {
  const UserProfileResult({
    required this.user,
    required this.isFollowing,
    required this.isOwnProfile,
    required this.items,
  });

  final User user;
  final bool isFollowing;
  final bool isOwnProfile;
  final List<Item> items;
}

class UserService {
  final _client = ApiClient.instance;
  final _itemService = ItemService();

  Future<User> updateProfile({
    String? name,
    String? phone,
    String? city,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/profile',
      data: {
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (city != null) 'city': city,
      },
    );
    return _parseUser(response.data);
  }

  Future<User> uploadAvatar(String filePath) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(filePath),
    });
    final response = await _client.upload<Map<String, dynamic>>(
      '/profile/avatar',
      data: formData,
    );
    return _parseUser(response.data);
  }

  Future<UserProfileResult> fetchUser(int userId) async {
    final response = await _client.get<Map<String, dynamic>>('/users/$userId');
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    final userJson = Map<String, dynamic>.from(data['user'] as Map);
    if (data['is_following'] != null) {
      userJson['is_following'] = data['is_following'];
    }
    final user = User.fromJson(userJson);
    final items = (data['items'] as List<dynamic>? ?? [])
        .map((e) => _itemService.mapItemPublic(e as Map<String, dynamic>))
        .toList();

    return UserProfileResult(
      user: user,
      isFollowing: data['is_following'] as bool? ?? user.isFollowing ?? false,
      isOwnProfile: data['is_own_profile'] as bool? ?? false,
      items: items,
    );
  }

  Future<({bool isFollowing, int followersCount, int followingCount})> follow(
    int userId,
  ) async {
    final response =
        await _client.post<Map<String, dynamic>>('/users/$userId/follow');
    return _parseFollowResponse(response.data);
  }

  Future<({bool isFollowing, int followersCount, int followingCount})>
      unfollow(int userId) async {
    final response =
        await _client.delete<Map<String, dynamic>>('/users/$userId/follow');
    return _parseFollowResponse(response.data);
  }

  Future<List<User>> fetchFollowers(int userId, {int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/users/$userId/followers',
      queryParameters: {'page': page},
    );
    return _parseUsersList(response.data);
  }

  Future<List<User>> fetchFollowing(int userId, {int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/users/$userId/following',
      queryParameters: {'page': page},
    );
    return _parseUsersList(response.data);
  }

  User _parseUser(Map<String, dynamic>? json) {
    final api = ApiResponse.fromJson(json!, (d) => d);
    if (!api.success) throw ApiException(api.message, errors: api.errors);
    final data = api.data as Map<String, dynamic>;
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  ({bool isFollowing, int followersCount, int followingCount})
      _parseFollowResponse(Map<String, dynamic>? json) {
    final api = ApiResponse.fromJson(json!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    return (
      isFollowing: data['is_following'] as bool? ?? false,
      followersCount: (data['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (data['following_count'] as num?)?.toInt() ?? 0,
    );
  }

  List<User> _parseUsersList(Map<String, dynamic>? json) {
    final api = ApiResponse.fromJson(json!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data as Map<String, dynamic>;
    return (data['users'] as List<dynamic>)
        .map((e) => User.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
