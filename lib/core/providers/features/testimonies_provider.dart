/// Testimonies & Praise Wall Riverpod providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../shared/services/mock_data_service.dart';
import 'gamification_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TESTIMONIES & PRAISE WALL
// ─────────────────────────────────────────────────────────────────────────────

class TestimoniesNotifier
    extends Notifier<AsyncValue<List<Testimony>>> {
  @override
  AsyncValue<List<Testimony>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    try {
      state = AsyncValue.data(List.from(MockDataService.testimonies));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTestimony({
    required String title,
    required String story,
    required String authorName,
    required String category,
    bool isAnonymous = false,
    String? relatedPrayerId,
  }) async {
    final testimony = Testimony(
      id: 'testimony_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      story: story,
      authorName: isAnonymous ? 'Anonymous Disciple' : authorName,
      isAnonymous: isAnonymous,
      createdAt: DateTime.now(),
      category: category,
      relatedPrayerId: relatedPrayerId,
      amenCount: 1,
    );

    MockDataService.addTestimony(testimony);
    await _reload();

    ref.read(gamificationNotifierProvider.notifier).recordDailyAction(
          bonusXp: 25,
        );
    ref.read(gamificationNotifierProvider.notifier).incrementBadge(
          'living_testimony',
        );
  }

  Future<void> react(String id, String reactionType) async {
    MockDataService.reactToTestimony(id, reactionType);
    await _reload();

    ref.read(gamificationNotifierProvider.notifier).recordDailyAction(
          bonusXp: 5,
        );
    ref.read(gamificationNotifierProvider.notifier).incrementBadge(
          'living_testimony',
        );
  }

  Future<void> refresh() => _reload();
}

final testimoniesNotifierProvider =
    NotifierProvider<TestimoniesNotifier, AsyncValue<List<Testimony>>>(
  TestimoniesNotifier.new,
);


