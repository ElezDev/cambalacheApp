import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../models/app_notification.dart';
import '../../models/item.dart';
import '../../providers/auth_provider.dart';
import '../../services/item_service.dart';
import '../../services/realtime_service.dart';
import '../../widgets/cards/item_card.dart';
import '../../widgets/common/rating_avatar.dart';
import '../../widgets/navigation/app_bottom_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _itemService = ItemService();
  List<Item> _myItems = [];
  bool _loadingItems = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
    context.read<AuthProvider>().refreshUser();
    RealtimeService.instance.onNotification = _onRealtimeNotification;
  }

  @override
  void dispose() {
    if (RealtimeService.instance.onNotification == _onRealtimeNotification) {
      RealtimeService.instance.onNotification = null;
    }
    super.dispose();
  }

  void _onRealtimeNotification(AppNotification notification) {
    if (!mounted) return;
    if (notification.type != NotificationType.followerReceived) return;
    context.read<AuthProvider>().incrementFollowersCount();
  }

  Future<void> _loadItems() async {
    final userId = context.read<AuthProvider>().user?.id;
    try {
      final result = await _itemService.fetchItems();
      if (mounted) {
        setState(() {
          _myItems =
              result.items.where((i) => i.user?.id == userId).toList();
          _loadingItems = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return MainShell(
      currentIndex: 4,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Stack(
                    children: [
                      UserAvatar(
                        name: user?.name ?? '',
                        imageUrl: user?.avatarUrl,
                        radius: 48,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () => context.push('/profile/edit'),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(
                              color: AppColors.forestDeep,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              PhosphorIconsLight.pencilSimple,
                              size: 16,
                              color: AppColors.cream,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.name ?? 'Usuario',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  if (user?.city != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      user!.city!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 12),
                  StarRating(rating: user?.reputationScore ?? 0),
                  const SizedBox(height: 24),
                  _StatsRow(
                    followers: user?.followersCount ?? 0,
                    following: user?.followingCount ?? 0,
                    publishedItems: _myItems.length,
                    onFollowersTap: user == null
                        ? null
                        : () => context.push('/users/${user.id}/followers'),
                    onFollowingTap: user == null
                        ? null
                        : () => context.push('/users/${user.id}/following'),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileAction(
                          icon: PhosphorIconsLight.pencilSimple,
                          label: 'Editar perfil',
                          onTap: () => context.push('/profile/edit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ProfileAction(
                          icon: PhosphorIconsLight.bell,
                          label: 'Notificaciones',
                          onTap: () => context.push('/notifications'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ProfileAction(
                    icon: PhosphorIconsLight.signOut,
                    label: 'Cerrar sesión',
                    onTap: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) context.go('/auth');
                    },
                  ),
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Mis publicaciones',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loadingItems)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.forestDeep),
              ),
            )
          else if (_myItems.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Aún no has publicado objetos',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ItemCard(
                    item: _myItems[index],
                    variant: ItemCardVariant.list,
                    onTap: () =>
                        context.push('/items/${_myItems[index].id}'),
                  ),
                  childCount: _myItems.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.followers,
    required this.following,
    required this.publishedItems,
    this.onFollowersTap,
    this.onFollowingTap,
  });

  final int followers;
  final int following;
  final int publishedItems;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.mintPale,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onFollowersTap,
              child: _StatItem(value: '$followers', label: 'seguidores'),
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.divider),
          Expanded(
            child: GestureDetector(
              onTap: onFollowingTap,
              child: _StatItem(value: '$following', label: 'siguiendo'),
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.divider),
          Expanded(
            child: _StatItem(
              value: '$publishedItems',
              label: 'objetos',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 24,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.forestDeep),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
