import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum StatusBadgeType { condition, itemStatus, proposalStatus }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.type = StatusBadgeType.condition,
  });

  final String label;
  final StatusBadgeType type;

  static String conditionLabel(String value) {
    return switch (value) {
      'nuevo' => 'Nuevo',
      'como_nuevo' => 'Como nuevo',
      'buen_estado' => 'Buen estado',
      'usado' => 'Usado',
      _ => value,
    };
  }

  static String itemStatusLabel(String value) {
    return switch (value) {
      'disponible' => 'Disponible',
      'en_negociacion' => 'En negociación',
      'intercambiado' => 'Intercambiado',
      'pausado' => 'Pausado',
      _ => value,
    };
  }

  static String proposalStatusLabel(String value) {
    return switch (value) {
      'pendiente' => 'Pendiente',
      'aceptada' => 'Aceptada',
      'rechazada' => 'Rechazada',
      'completada' => 'Completada',
      'cancelada' => 'Cancelada',
      _ => value,
    };
  }

  Color get _backgroundColor {
    if (type == StatusBadgeType.proposalStatus) {
      return switch (label.toLowerCase()) {
        'pendiente' => AppColors.badgeNegotiating,
        'aceptada' => AppColors.badgeNew,
        'completada' => AppColors.badgeExchanged,
        _ => AppColors.badgeUsed,
      };
    }
    if (type == StatusBadgeType.itemStatus) {
      return switch (label.toLowerCase()) {
        'en_negociacion' => AppColors.badgeNegotiating,
        'intercambiado' => AppColors.badgeExchanged,
        _ => AppColors.badgeNew,
      };
    }
    return switch (label.toLowerCase()) {
      'nuevo' || 'como_nuevo' => AppColors.badgeNew,
      'en_negociacion' || 'pendiente' => AppColors.badgeNegotiating,
      _ => AppColors.badgeUsed,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.forestDeep,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
