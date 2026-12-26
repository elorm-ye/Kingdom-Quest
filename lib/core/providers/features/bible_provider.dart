/// Bible Reader & Reading Plans Riverpod providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';
import '../../supabase/supabase_config.dart';
import '../../../shared/services/bible_service.dart';
import 'gamification_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DAILY VERSE (local rotation)
// ─────────────────────────────────────────────────────────────────────────────

final dailyVerseProvider = Provider<Map<String, String>>((ref) {
  if (!SupabaseConfig.isConfigured) return MockDataService.getDailyVerse();
  return ref.read(dataServiceProvider).getDailyVerse();
});

// ─────────────────────────────────────────────────────────────────────────────
// BIBLE READER & READING PLANS
// ─────────────────────────────────────────────────────────────────────────────

class BibleSelectedBookNotifier extends Notifier<BibleBook> {
  @override
  BibleBook build() {
    return BibleService.books.firstWhere(
      (b) => b.name == 'John',
      orElse: () => BibleService.books.first,
    );
  }

  @override
  set state(BibleBook book) => super.state = book;
}

final bibleSelectedBookProvider =
    NotifierProvider<BibleSelectedBookNotifier, BibleBook>(
  BibleSelectedBookNotifier.new,
);

class BibleSelectedChapterNotifier extends Notifier<int> {
  @override
  int build() => 1;

  @override
  set state(int chapter) => super.state = chapter;
}

final bibleSelectedChapterNumberProvider =
    NotifierProvider<BibleSelectedChapterNotifier, int>(
  BibleSelectedChapterNotifier.new,
);

class BibleFontSizeNotifier extends Notifier<double> {
  @override
  double build() => 17.0;

  @override
  set state(double size) => super.state = size;
}

final bibleFontSizeProvider =
    NotifierProvider<BibleFontSizeNotifier, double>(
  BibleFontSizeNotifier.new,
);

final bibleCurrentChapterProvider = Provider<BibleChapter>((ref) {
  final book = ref.watch(bibleSelectedBookProvider);
  final chapterNumber = ref.watch(bibleSelectedChapterNumberProvider);
  return BibleService.getChapter(book.name, chapterNumber);
});

class ReadingPlanProgressNotifier
    extends Notifier<Map<String, List<int>>> {
  @override
  Map<String, List<int>> build() {
    _loadAll();
    return {};
  }

  Future<void> _loadAll() async {
    final progressMap = <String, List<int>>{};
    for (final plan in BibleService.readingPlans) {
      final days = await BibleService.getCompletedDayNumbers(plan.id);
      progressMap[plan.id] = days;
    }
    state = progressMap;
  }

  Future<void> toggleDay({
    required String planId,
    required int dayNumber,
    required bool completed,
  }) async {
    await BibleService.toggleDayCompletion(planId, dayNumber, completed);
    final current = Map<String, List<int>>.from(state);
    final list = List<int>.from(current[planId] ?? []);
    if (completed) {
      if (!list.contains(dayNumber)) list.add(dayNumber);
    } else {
      list.remove(dayNumber);
    }
    current[planId] = list;
    state = current;

    if (completed) {
      // Award devotional quest & check if plan finished
      final plan = BibleService.readingPlans.firstWhere(
        (p) => p.id == planId,
        orElse: () => BibleService.readingPlans.first,
      );
      ref.read(gamificationNotifierProvider.notifier).recordDailyAction(
            devotional: true,
            bonusXp: 20,
          );
      if (list.length >= plan.days.length) {
        ref.read(gamificationNotifierProvider.notifier).incrementBadge(
              'wisdom_seeker',
            );
      }
    }
  }

  Future<void> refresh() => _loadAll();
}

final readingPlanProgressNotifierProvider =
    NotifierProvider<ReadingPlanProgressNotifier, Map<String, List<int>>>(
  ReadingPlanProgressNotifier.new,
);

