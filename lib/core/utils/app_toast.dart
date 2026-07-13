import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../network/api_exception.dart';
import '../theme/app_colors.dart';

String friendlyError(Object error) {
  if (error is ApiException) return error.message;
  if (error is DioException) {
    final nested = error.error;
    if (nested is ApiException) return nested.message;
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'La conexión tardó demasiado';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'No hay conexión con el servidor';
    }
    return error.message ?? 'Error de conexión';
  }
  final text = error.toString();
  if (text.startsWith('Exception: ')) {
    return text.substring(11);
  }
  return text;
}

abstract final class AppToast {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: AppColors.cream,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor:
              isError ? AppColors.error : AppColors.forestDeep,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  static void error(BuildContext context, Object error) {
    show(context, friendlyError(error), isError: true);
  }

  static void success(BuildContext context, String message) {
    show(context, message);
  }
}
