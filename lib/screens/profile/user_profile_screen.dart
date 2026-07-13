import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/app_toast.dart';
import '../../models/app_notification.dart';
import '../../models/item.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../services/realtime_service.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/app_buttons.dart';
import '../../widgets/cards/item_card.dart';
import '../../widgets/common/rating_avatar.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key, required this.userId});

  final int userId;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _service = UserService();
  User? _user;
  List<Item> _items = [];
  bool _loading = true;
  bool _isFollowing = false;
  bool _isOwnProfile = false;
  bool _followBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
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
    if (!mounted || _user == null) return;
    if (notification.type != NotificationType.followerReceived) return;
    if (!_isOwnProfile) return;
    setState(() {
      _user = _user!.copyWith(followersCount: _user!.followersCount + 1);
    });
    context.read<AuthProvider>().incrementFollowersCount();
  }

  Future<void> _load() async {
    try {
      final result = await _service.fetchUser(widget.userId);
      if (!mounted) return;
      setState(() {
        _user = result.user;
        _items = result.items;
        _isFollowing = result.isFollowing;
        _isOwnProfile = result.isOwnProfile;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      AppToast.error(context, e);
    }
  }

  Future<void> _toggleFollow() async {
    if (_user == null || _followBusy) return;
    setState(() => _followBusy = true);
    try {
      final result = _isFollowing
          ? await _service.unfollow(_user!.id)
          : await _service.follow(_user!.id);
      if (!mounted) return;
      setState(() {
        _isFollowing = result.isFollowing;
        _user = _user!.copyWith(
          followersCount: result.followersCount,
          followingCount: result.followingCount,
          isFollowing: result.isFollowing,
        );
        _followBusy = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _followBusy = false);
        AppToast.error(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            PhosphorIconsLight.arrowLeft,
            color: AppColors.forestDeep,
          ),
        ),
        title: Text(
          _user?.name ?? 'Perfil',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          if (_isOwnProfile)
            IconButton(
              onPressed: () => context.push('/profile/edit'),
              icon: Icon(
                PhosphorIconsLight.pencilSimple,
                color: AppColors.forestDeep,
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.forestDeep),
            )
          : _user == null
              ? Center(
                  child: Text(
                    'Usuario no encontrado',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              UserAvatar(
                                name: _user!.name,
                                imageUrl: _user!.avatarUrl,
                                radius: 48,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _user!.name,
                                style:
                                    Theme.of(context).textTheme.displaySmall,
                              ),
                              if (_user!.city != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _user!.city!,
                                  style:
                                      Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                              const SizedBox(height: 12),
                              StarRating(rating: _user!.reputationScore),
                              const SizedBox(height: 24),
                              _FollowStats(
                                followers: _user!.followersCount,
                                following: _user!.followingCount,
                                items: _items.length,
                                onFollowersTap: () => context.push(
                                  '/users/${_user!.id}/followers',
                                ),
                                onFollowingTap: () => context.push(
                                  '/users/${_user!.id}/following',
                                ),
                              ),
                              if (!_isOwnProfile) ...[
                                const SizedBox(height: 20),
                                PrimaryButton(
                                  label: _isFollowing
                                      ? 'Siguiendo'
                                      : 'Seguir',
                                  isLoading: _followBusy,
                                  icon: _isFollowing
                                      ? PhosphorIconsLight.userMinus
                                      : PhosphorIconsLight.userPlus,
                                  onPressed:
                                      _followBusy ? null : _toggleFollow,
                                ),
                              ],
                              const SizedBox(height: 32),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Publicaciones',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_items.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Sin publicaciones',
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
                                item: _items[index],
                                variant: ItemCardVariant.list,
                                onTap: () => context
                                    .push('/items/${_items[index].id}'),
                              ),
                              childCount: _items.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}

class _FollowStats extends StatelessWidget {
  const _FollowStats({
    required this.followers,
    required this.following,
    required this.items,
    required this.onFollowersTap,
    required this.onFollowingTap,
  });

  final int followers;
  final int following;
  final int items;
  final VoidCallback onFollowersTap;
  final VoidCallback onFollowingTap;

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
              child: _Stat(value: '$followers', label: 'seguidores'),
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.divider),
          Expanded(
            child: GestureDetector(
              onTap: onFollowingTap,
              child: _Stat(value: '$following', label: 'siguiendo'),
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.divider),
          Expanded(
            child: _Stat(value: '$items', label: 'objetos'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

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
