import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/constants/api_config.dart';
import '../../core/theme/app_colors.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';
import '../../widgets/badges/status_badge.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/common/rating_avatar.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final int itemId;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final _itemService = ItemService();
  Item? _item;
  bool _loading = true;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final item = await _itemService.fetchItem(widget.itemId);
      if (mounted) setState(() {
        _item = item;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.forestDeep),
        ),
      );
    }

    final item = _item;
    if (item == null) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(),
        body: const Center(child: Text('Objeto no encontrado')),
      );
    }

    final images = item.images.isNotEmpty
        ? item.images
        : [ItemImage(id: 0, url: '', isPrimary: true)];

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColors.cream,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: Icon(
                PhosphorIconsLight.arrowLeft,
                color: AppColors.forestDeep,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _imageIndex = i),
                    itemBuilder: (_, i) {
                      final url = ApiConfig.resolveImageUrl(images[i].url);
                      if (url.isEmpty) {
                        return Container(color: AppColors.mintPale);
                      }
                      return CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                  if (images.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(images.length, (i) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _imageIndex ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == _imageIndex
                                  ? AppColors.cream
                                  : AppColors.cream.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: StatusBadge.conditionLabel(item.condition),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: StatusBadge.itemStatusLabel(item.status),
                        type: StatusBadgeType.itemStatus,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  if (item.city != null)
                    Row(
                      children: [
                        Icon(
                          PhosphorIconsLight.mapPin,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.city!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (item.distance != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '· ${item.distance!.toStringAsFixed(1)} km',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  const SizedBox(height: 20),
                  Text(
                    item.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (item.wantsDescription != null &&
                      item.wantsDescription!.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.mintPale,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Busca a cambio de...',
                            style:
                                Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.wantsDescription!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  if (item.user != null) ...[
                    Text(
                      'Publicado por',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => context.push('/users/${item.user!.id}'),
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        children: [
                          UserAvatar(
                            name: item.user!.name,
                            imageUrl: item.user!.avatarUrl,
                            radius: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.user!.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall,
                                ),
                                StarRating(
                                  rating: item.user!.reputationScore,
                                  size: 13,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            PhosphorIconsLight.caretRight,
                            color: AppColors.forestDeep
                                .withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  PrimaryButton(
                    label: 'Proponer intercambio',
                    icon: PhosphorIconsLight.arrowsLeftRight,
                    onPressed: () =>
                        context.push('/items/${item.id}/propose'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
