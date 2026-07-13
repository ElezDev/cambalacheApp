import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/constants/api_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../models/proposal.dart';
import '../../widgets/badges/status_badge.dart';
import '../../widgets/buttons/app_buttons.dart';

class ProposalCard extends StatelessWidget {
  const ProposalCard({
    super.key,
    required this.proposal,
    this.onTap,
    this.onAccept,
    this.onReject,
    this.onComplete,
    this.isLoading = false,
    this.subtitle,
  });

  final Proposal proposal;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onComplete;
  final bool isLoading;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final offered = proposal.offeredItem;
    final requested = proposal.requestedItem;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: StatusBadge.proposalStatusLabel(proposal.status),
                  type: StatusBadgeType.proposalStatus,
                ),
                const Spacer(),
                if (proposal.createdAt != null)
                  Text(
                    _formatDate(proposal.createdAt!),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MiniItemPreview(
                    title: offered?.title ?? 'Tu objeto',
                    imageUrl: offered?.primaryImageUrl,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.mintPale,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      PhosphorIconsLight.arrowsLeftRight,
                      size: 18,
                      color: AppColors.forestDeep,
                    ),
                  ),
                ),
                Expanded(
                  child: _MiniItemPreview(
                    title: requested?.title ?? 'Su objeto',
                    imageUrl: requested?.primaryImageUrl,
                  ),
                ),
              ],
            ),
            if (proposal.message != null && proposal.message!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                proposal.message!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.forestDeep.withValues(alpha: 0.7),
                    ),
              ),
            ],
            if (onAccept != null || onReject != null || onComplete != null) ...[
              const SizedBox(height: 16),
              if (onAccept != null && onReject != null)
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Rechazar',
                        onPressed: isLoading ? null : onReject,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Aceptar',
                        onPressed: isLoading ? null : onAccept,
                        isLoading: isLoading,
                        expand: true,
                      ),
                    ),
                  ],
                )
              else if (onComplete != null)
                PrimaryButton(
                  label: 'Marcar completado',
                  onPressed: isLoading ? null : onComplete,
                  isLoading: isLoading,
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) return 'Hace ${diff.inDays}d';
    if (diff.inHours > 0) return 'Hace ${diff.inHours}h';
    return 'Ahora';
  }
}

class _MiniItemPreview extends StatelessWidget {
  const _MiniItemPreview({required this.title, this.imageUrl});

  final String title;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = ApiConfig.resolveImageUrl(imageUrl ?? '');
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 64,
            width: double.infinity,
            child: url.isNotEmpty
                ? CachedNetworkImage(imageUrl: url, fit: BoxFit.cover)
                : Container(color: AppColors.mintPale),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
