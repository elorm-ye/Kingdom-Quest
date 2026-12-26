/// Gamification & Youth Engagement Riverpod providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../shared/services/gamification_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// GAMIFICATION & YOUTH ENGAGEMENT (STREAKS & BADGES)
// ─────────────────────────────────────────────────────────────────────────────

class GamificationState {
  final QuestStreak streak;
  final List<MilestoneBadge> badges;

  const GamificationState({
    required this.streak,
    required this.badges,
  });

  GamificationState copyWith({
    QuestStreak? streak,
    List<MilestoneBadge>? badges,
  }) {
    return GamificationState(
      streak: streak ?? this.streak,
      badges: badges ?? this.badges,
    );
  }
}

class GamificationNotifier
    extends Notifier<AsyncValue<GamificationState>> {
  @override
  AsyncValue<GamificationState> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    try {
      final streak = await GamificationService.loadStreak();
      final badges = await GamificationService.loadBadges();
      state = AsyncValue.data(
        GamificationState(streak: streak, badges: badges),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> recordDailyAction({
    bool devotional = false,
    bool bibleReading = false,
    bool prayer = false,
    int bonusXp = 10,
  }) async {
    final updatedStreak = await GamificationService.recordDailyAction(
      devotional: devotional,
      bibleReading: bibleReading,
      prayer: prayer,
      bonusXp: bonusXp,
    );

    // Check streak badges
    if (updatedStreak.currentStreak >= 3) {
      await GamificationService.incrementBadgeProgress('fervent_spirit', 3);
    }

    final badges = await GamificationService.loadBadges();
    state = AsyncValue.data(
      GamificationState(streak: updatedStreak, badges: badges),
    );
  }

  Future<void> incrementBadge(String badgeId, [int amount = 1]) async {
    final updatedBadges = await GamificationService.incrementBadgeProgress(
      badgeId,
      amount,
    );
    final streak = await GamificationService.loadStreak();
    state = AsyncValue.data(
      GamificationState(streak: streak, badges: updatedBadges),
    );
  }

  Future<void> submitTriviaScore({
    required String quizId,
    required int score,
    required int totalQuestions,
  }) async {
    final xpEarned = score * 15;
    await recordDailyAction(bibleReading: true, bonusXp: xpEarned);

    if (score == totalQuestions && totalQuestions > 0) {
      await incrementBadge('bible_scholar', 1);
    }
  }

  Future<void> refresh() => _reload();
}

final gamificationNotifierProvider =
    NotifierProvider<GamificationNotifier, AsyncValue<GamificationState>>(
  GamificationNotifier.new,
);


