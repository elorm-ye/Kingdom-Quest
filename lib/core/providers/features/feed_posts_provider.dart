/// Church Feed Posts Riverpod providers.
library;

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CHURCH FEED POSTS (SUNDAY & MEETING MOMENTS)
// ─────────────────────────────────────────────────────────────────────────────

final feedPostsProvider = FutureProvider<List<ChurchFeedPost>>((ref) async {
  try {
    final profile = await ref.watch(currentUserModelProvider.future);
    return await ref
        .read(dataServiceProvider)
        .fetchFeedPosts(churchId: profile?.churchId);
  } catch (e) {
    debugPrint('feedPostsProvider.fetch: $e');
    return MockDataService.feedPosts;
  }
});

class FeedPostsNotifier
    extends Notifier<AsyncValue<List<ChurchFeedPost>>> {
  @override
  AsyncValue<List<ChurchFeedPost>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final posts = await ref
          .read(dataServiceProvider)
          .fetchFeedPosts(churchId: profile?.churchId);
      state = AsyncValue.data(posts);
    } catch (e) {
      debugPrint('FeedPostsNotifier._reload: $e');
      state = AsyncValue.data(List.from(MockDataService.feedPosts));
    }
  }

  Future<void> toggleLike(String postId) async {
    // Optimistic UI update
    final currentList = state.value ?? [];
    final updatedList = currentList.map((post) {
      if (post.id == postId) {
        final newLiked = !post.isLiked;
        final newCount = newLiked
            ? post.likesCount + 1
            : (post.likesCount > 0 ? post.likesCount - 1 : 0);
        return post.copyWith(isLiked: newLiked, likesCount: newCount);
      }
      return post;
    }).toList();

    state = AsyncValue.data(updatedList);
    MockDataService.toggleFeedPostLike(postId);

    try {
      await ref.read(dataServiceProvider).toggleFeedPostLike(postId);
    } catch (e) {
      debugPrint('FeedPostsNotifier.toggleLike: $e');
    }
  }

  Future<void> createPost({
    required String title,
    required String caption,
    required String meetingType,
    required DateTime meetingDate,
    required List<String> imageUrls,
    List<File>? localFiles,
  }) async {
    final profile = await ref.read(currentUserModelProvider.future);
    final uploadedUrls = <String>[...imageUrls];

    // Upload local files to Supabase Storage if present
    if (localFiles != null && localFiles.isNotEmpty) {
      for (final file in localFiles) {
        try {
          final url = await ref.read(storageServiceProvider).uploadFeedImage(
            adminId: profile?.id ?? 'admin_001',
            file: file,
          );
          uploadedUrls.add(url);
        } catch (e) {
          debugPrint('FeedPostsNotifier.createPost.upload: $e');
          // If upload fails (e.g. offline/demo), store path as fallback
          uploadedUrls.add(file.path);
        }
      }
    }

    final newPost = ChurchFeedPost(
      id: 'feed_${DateTime.now().millisecondsSinceEpoch}',
      churchId: profile?.churchId ?? 'church_001',
      title: title,
      caption: caption,
      imageUrls: uploadedUrls,
      meetingDate: meetingDate,
      meetingType: meetingType,
      authorName: profile?.displayName ?? 'Media Ministry',
      authorAvatarUrl: profile?.avatarUrl,
      likesCount: 0,
      isLiked: false,
      createdAt: DateTime.now(),
    );

    MockDataService.addFeedPost(newPost);

    try {
      await ref.read(dataServiceProvider).createFeedPost(
        title: title,
        caption: caption,
        imageUrls: uploadedUrls,
        meetingDate: meetingDate,
        meetingType: meetingType,
        churchId: profile?.churchId,
        authorName: profile?.displayName ?? 'Media Ministry',
        authorAvatarUrl: profile?.avatarUrl,
      );
    } catch (e) {
      debugPrint('FeedPostsNotifier.createPost: $e');
    }

    await _reload();
  }

  Future<void> deletePost(String postId) async {
    final currentList = state.value ?? [];
    state = AsyncValue.data(currentList.where((p) => p.id != postId).toList());
    MockDataService.deleteFeedPost(postId);

    try {
      await ref.read(dataServiceProvider).deleteFeedPost(postId);
    } catch (e) {
      debugPrint('FeedPostsNotifier.deletePost: $e');
    }

    await _reload();
  }

  Future<void> refresh() => _reload();
}

final feedPostsNotifierProvider =
    NotifierProvider<FeedPostsNotifier, AsyncValue<List<ChurchFeedPost>>>(
      FeedPostsNotifier.new,
    );


