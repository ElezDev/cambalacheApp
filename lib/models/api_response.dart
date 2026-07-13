import '../core/utils/json_parsers.dart';

class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  final bool success;
  final String message;
  final T? data;
  final dynamic errors;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromData,
  ) {
    return ApiResponse(
      success: parseBool(json['success']) ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : json['data'] as T?,
      errors: json['errors'],
    );
  }
}

class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    this.perPage,
    this.total,
  });

  final int currentPage;
  final int lastPage;
  final int? perPage;
  final int? total;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: parseInt(json['current_page']) ?? 1,
      lastPage: parseInt(json['last_page']) ?? 1,
      perPage: parseInt(json['per_page']),
      total: parseInt(json['total']),
    );
  }

  bool get hasMore => currentPage < lastPage;
}
