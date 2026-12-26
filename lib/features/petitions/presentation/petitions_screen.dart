import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import 'package:kingdom_quest/core/providers/features/feature_providers_barrel.dart';
import '../../../shared/models/petition.dart';
import '../../../shared/widgets/app_pop_scope.dart';
import '../../../shared/widgets/kq_refreshable_list.dart';

class PetitionsScreen extends ConsumerWidget {
  const PetitionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final asyncPetitions = ref.watch(petitionsNotifierProvider);
    final petitions = asyncPetitions.value ?? [];

    return AppPopScope(
      fallbackRoute: '/home',
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallbackRoute: '/home'),
          title: const Text('Petitions'),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/submit-petition'),
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            const OfflineBanner(),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: KQRefreshableList(
                onRefresh: () => ref.read(petitionsNotifierProvider.notifier).refresh(),
                isLoading: asyncPetitions.isLoading && petitions.isEmpty,
                isEmpty: petitions.isEmpty && !asyncPetitions.isLoading,
                emptyTitle: 'No petitions yet',
                emptySubtitle:
                    'Be the first to submit a petition to your church leadership.',
                emptyIcon: Icons.note_outlined,
                onEmptyAction: () => context.push('/submit-petition'),
                emptyActionLabel: 'Submit a Petition',
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  itemCount: petitions.length,
                  itemBuilder: (context, i) {
                    final p = petitions[i];
                    final statusColor = switch (p.status) {
                      PetitionStatus.pending => AppColors.other,
                      PetitionStatus.underReview => AppColors.education,
                      PetitionStatus.resolved => AppColors.healing,
                    };

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      p.status.label,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: statusColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _timeAgo(p.createdAt),
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                p.subject,
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                p.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_outline,
                                    size: 14,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    p.isAnonymous
                                        ? (p.anonymousDisplayName ?? 'Anonymous')
                                        : (p.submitterName ?? 'Member'),
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return '${diff.inMinutes}m ago';
  }
}
