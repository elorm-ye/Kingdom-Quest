/// Daily Inspiration Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DAILY INSPIRATION
// ─────────────────────────────────────────────────────────────────────────────

class InspirationsNotifier
    extends Notifier<AsyncValue<List<Inspiration>>> {
  @override
  AsyncValue<List<Inspiration>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchInspirations(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('InspirationsNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.inspirations);
    }
  }

  Future<void> toggleLike({
    required String inspirationId,
    required bool currentlyLiked,
  }) async {
    await ref
        .read(dataServiceProvider)
        .toggleInspirationLike(
          inspirationId: inspirationId,
          currentlyLiked: currentlyLiked,
        );
    await _reload();
  }

  Future<void> publish({
    required String title,
    required String content,
    required String type,
    String? bibleReference,
    String? mediaUrl,
  }) async {
    final profile = await ref.read(currentUserModelProvider.future);
    await ref
        .read(dataServiceProvider)
        .publishInspiration(
          title: title,
          content: content,
          type: type,
          bibleReference: bibleReference,
          mediaUrl: mediaUrl,
          churchId: profile?.churchId,
        );
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final inspirationsNotifierProvider =
    NotifierProvider<InspirationsNotifier, AsyncValue<List<Inspiration>>>(
      InspirationsNotifier.new,
    );


