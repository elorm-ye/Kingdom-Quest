/// Personal Sermon Notes & Journal Riverpod providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../shared/services/mock_data_service.dart';
import 'gamification_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PERSONAL SERMON NOTES & JOURNAL
// ─────────────────────────────────────────────────────────────────────────────

class PersonalNotesNotifier
    extends Notifier<AsyncValue<List<PersonalNote>>> {
  @override
  AsyncValue<List<PersonalNote>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    try {
      state = AsyncValue.data(List.from(MockDataService.personalNotes));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addNote({
    required String title,
    required String content,
    List<String> scriptures = const [],
    String? linkedSermon,
    int colorIndex = 0,
  }) async {
    final newNote = PersonalNote(
      id: 'note_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      content: content,
      scriptureReferences: scriptures,
      linkedSermonTitle: linkedSermon,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      colorIndex: colorIndex,
    );

    MockDataService.addPersonalNote(newNote);
    await _reload();

    // Gamification progress for Berean Mindset
    ref.read(gamificationNotifierProvider.notifier).recordDailyAction(
          devotional: true,
          bonusXp: 15,
        );
    ref.read(gamificationNotifierProvider.notifier).incrementBadge(
          'berean_mind',
        );
  }

  Future<void> updateNote(PersonalNote note) async {
    MockDataService.updatePersonalNote(note.copyWith(updatedAt: DateTime.now()));
    await _reload();
  }

  Future<void> deleteNote(String id) async {
    MockDataService.deletePersonalNote(id);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final personalNotesNotifierProvider =
    NotifierProvider<PersonalNotesNotifier, AsyncValue<List<PersonalNote>>>(
  PersonalNotesNotifier.new,
);


