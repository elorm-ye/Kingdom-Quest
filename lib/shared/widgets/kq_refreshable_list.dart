/// A reusable list wrapper with pull-to-refresh, shimmer loading, and empty state.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/providers/app_providers.dart';

/// Wraps any scrollable list with pull-to-refresh, shimmer loading state,
/// and empty-state illustration.
class KQRefreshableList extends ConsumerWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final bool isLoading;
  final bool isEmpty;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
  final VoidCallback? onEmptyAction;
  final String? emptyActionLabel;

  const KQRefreshableList({
    super.key,
    required this.child,
    required this.onRefresh,
    required this.isLoading,
    required this.isEmpty,
    this.emptyTitle = 'Nothing here yet',
    this.emptySubtitle = 'Pull to refresh or be the first to add something.',
    this.emptyIcon = Icons.inbox_outlined,
    this.onEmptyAction,
    this.emptyActionLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isLoading) {
      return const _KQShimmerList();
    }

    if (isEmpty) {
      return _KQEmptyState(
        title: emptyTitle,
        subtitle: emptySubtitle,
        icon: emptyIcon,
        onAction: onEmptyAction,
        actionLabel: emptyActionLabel,
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.terracotta,
      child: child,
    );
  }
}

/// Shimmer loading placeholder for list screens.
class _KQShimmerList extends StatelessWidget {
  const _KQShimmerList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: 6,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Shimmer.fromColors(
          baseColor: AppColors.linen,
          highlightColor: AppColors.borderLight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: AppSpacing.xl,
                decoration: BoxDecoration(
                  color: AppColors.linen,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 200,
                height: AppSpacing.md,
                decoration: BoxDecoration(
                  color: AppColors.linen,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
              Container(
                width: 120,
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  color: AppColors.linen,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty state illustration with optional action.
class _KQEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionLabel;

  const _KQEmptyState({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.muted),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.umber,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                ),
            textAlign: TextAlign.center,
          ),
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton.tonal(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Offline connectivity banner shown when the device has no network.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);

    return isOnline.when(
      data: (online) {
        if (online) return const SizedBox.shrink();
        return Container(
          color: AppColors.alert.withValues(alpha: 0.1),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: AppSpacing.iconSm, color: AppColors.alert),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'You appear to be offline. Showing cached data.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.alert),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
