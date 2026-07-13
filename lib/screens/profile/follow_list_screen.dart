import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/user.dart';
import '../../services/user_service.dart';
import '../../widgets/common/rating_avatar.dart';

enum FollowListType { followers, following }

class FollowListScreen extends StatefulWidget {
  const FollowListScreen({
    super.key,
    required this.userId,
    required this.type,
  });

  final int userId;
  final FollowListType type;

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> {
  final _service = UserService();
  List<User> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final users = widget.type == FollowListType.followers
          ? await _service.fetchFollowers(widget.userId)
          : await _service.fetchFollowing(widget.userId);
      if (mounted) {
        setState(() {
          _users = users;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        AppToast.error(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.type == FollowListType.followers
        ? 'Seguidores'
        : 'Siguiendo';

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
        title: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.forestDeep),
            )
          : _users.isEmpty
              ? Center(
                  child: Text(
                    'Nadie aquí todavía',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _users.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final user = _users[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: UserAvatar(
                          name: user.name,
                          imageUrl: user.avatarUrl,
                          radius: 24,
                        ),
                        title: Text(
                          user.name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        subtitle: user.city != null
                            ? Text(
                                user.city!,
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            : null,
                        trailing: Icon(
                          PhosphorIconsLight.caretRight,
                          color: AppColors.forestDeep.withValues(alpha: 0.5),
                        ),
                        onTap: () => context.push('/users/${user.id}'),
                      );
                    },
                  ),
                ),
    );
  }
}
