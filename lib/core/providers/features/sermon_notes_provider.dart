/// Sermon Notes Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SERMON NOTES
// ─────────────────────────────────────────────────────────────────────────────

class SermonNotesNotifier
    extends Notifier<AsyncValue<List<SermonNote>>> {
  @override
  AsyncValue<List<SermonNote>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchSermonNotes(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('SermonNotesNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.sermonNotes);
    }
  }

  Future<void> publish({
    required String title,
    required String preacherName,
    required String scriptureReference,
    required String content,
    required DateTime sermonDate,
    String? imageUrl,
  }) async {
    final profile = await ref.read(currentUserModelProvider.future);
    await ref
        .read(dataServiceProvider)
        .publishSermonNote(
          title: title,
          preacherName: preacherName,
          scriptureReference: scriptureReference,
          content: content,
          sermonDate: sermonDate,
          imageUrl: imageUrl,
          churchId: profile?.churchId,
        );
    await _reload();
  }

  Future<void> update({
    required String id,
    required String title,
    required String preacherName,
    required String scriptureReference,
    required String content,
    required DateTime sermonDate,
    String? imageUrl,
  }) async {
    await ref
        .read(dataServiceProvider)
        .updateSermonNote(
          id: id,
          title: title,
          preacherName: preacherName,
          scriptureReference: scriptureReference,
          content: content,
          sermonDate: sermonDate,
          imageUrl: imageUrl,
        );
    await _reload();
  }

  Future<void> delete(String id) async {
    await ref.read(dataServiceProvider).deleteSermonNote(id);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final sermonNotesNotifierProvider =
    NotifierProvider<SermonNotesNotifier, AsyncValue<List<SermonNote>>>(
      SermonNotesNotifier.new,
    );


