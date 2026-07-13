import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppShadows {
  static List<BoxShadow> soft = [
    BoxShadow(
      color: AppColors.forestDeep.withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: AppColors.forestDeep.withValues(alpha: 0.03),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.forestDeep.withValues(alpha: 0.08),
      blurRadius: 32,
      offset: const Offset(0, 12),
      spreadRadius: -8,
    ),
  ];

  static List<BoxShadow> floating = [
    BoxShadow(
      color: AppColors.forestDeep.withValues(alpha: 0.1),
      blurRadius: 40,
      offset: const Offset(0, 16),
      spreadRadius: -12,
    ),
  ];
}
