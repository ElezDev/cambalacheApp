import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/theme/app_colors.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.size = 14,
    this.maxStars = 5,
  });

  final double rating;
  final double size;
  final int maxStars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (index) {
        final filled = index < rating.floor();
        final half = !filled && index < rating;
        return Icon(
          filled
              ? PhosphorIconsFill.star
              : half
                  ? PhosphorIconsFill.starHalf
                  : PhosphorIconsLight.star,
          size: size,
          color: AppColors.forestDeep,
        );
      }),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.imageUrl,
    this.name = '',
    this.radius = 24,
  });

  final String? imageUrl;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.sageLight,
      backgroundImage:
          imageUrl != null && imageUrl!.isNotEmpty ? NetworkImage(imageUrl!) : null,
      child: imageUrl == null || imageUrl!.isEmpty
          ? Text(
              initial,
              style: TextStyle(
                color: AppColors.forestDeep,
                fontWeight: FontWeight.w600,
                fontSize: radius * 0.7,
              ),
            )
          : null,
    );
  }
}
