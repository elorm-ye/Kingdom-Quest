/// Community Forum Riverpod providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// COMMUNITY FORUM — Realtime via Supabase stream
// ─────────────────────────────────────────────────────────────────────────────

final forumPostsStreamProvider = StreamProvider<List<ForumPost>>((ref) {
  final ds = ref.watch(dataServiceProvider);
  return ds.forumPostsStream().map((rows) {
    return rows
        .where((m) => m['is_removed'] != true)
        .map(
          (m) => ForumPost(
            id: m['id'],
            title: m['title'],
            content: m['content'],
            displayName: m['display_name'] as String? ?? 'Anonymous Member',
            likeCount: m['like_count'] as int? ?? 0,
            commentCount: m['comment_count'] as int? ?? 0,
            voteScore: m['vote_score'] as int? ?? 0,
            createdAt: DateTime.parse(m['created_at']),
          ),
        )
        .toList();
  }).handleError((_, _) {
    return MockDataService.forumPosts;
  });
});

class ForumNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> createPost({
    required String title,
    required String content,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    try {
      final profile = await ref.read(currentUserModelProvider.future);
      await ref
          .read(dataServiceProvider)
          .createForumPost(
            title: title,
            content: content,
            displayName: displayName,
            churchId: profile?.churchId,
          );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removePost(String postId) async {
    await ref.read(dataServiceProvider).removeForumPost(postId);
  }

  Future<void> dismissReport(String postId) async {
    await ref.read(dataServiceProvider).dismissForumReport(postId);
  }

  Future<void> reportPost({
    required String postId,
    required String reason,
  }) async {
    await ref
        .read(dataServiceProvider)
        .reportForumPost(postId: postId, reason: reason);
  }
}

final forumNotifierProvider = NotifierProvider<ForumNotifier, AsyncValue<void>>(
  ForumNotifier.new,
);


