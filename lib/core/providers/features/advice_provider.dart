/// Advice Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ADVICE
// ─────────────────────────────────────────────────────────────────────────────

class AdviceNotifier
    extends Notifier<AsyncValue<List<AdviceRequest>>> {
  @override
  AsyncValue<List<AdviceRequest>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchAdviceRequests(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('AdviceNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.adviceRequests);
    }
  }

  Future<void> submit({
    required String title,
    required String description,
    required bool isAnonymous,
    required String displayName,
  }) async {
    final profile = await ref.read(currentUserModelProvider.future);
    final newMock = AdviceRequest(
      id: 'adv_${DateTime.now().millisecondsSinceEpoch}',
      userId: profile?.id ?? 'user_001',
      title: title,
      description: description,
      isAnonymous: isAnonymous,
      submitterName: isAnonymous ? null : displayName,
      anonymousDisplayName: isAnonymous
          ? (profile?.anonymousName ?? 'Anonymous Member')
          : null,
      status: AdviceStatus.pending,
      createdAt: DateTime.now(),
    );
    MockDataService.addAdviceRequest(newMock);

    try {
      await ref
          .read(dataServiceProvider)
          .submitAdviceRequest(
            title: title,
            description: description,
            isAnonymous: isAnonymous,
            displayName: displayName,
            churchId: profile?.churchId,
          );
    } catch (e) {
      debugPrint('AdviceNotifier.submit: $e');
    }
    await _reload();
  }

  Future<void> reply({
    required String adviceRequestId,
    required String message,
    required List<String> bibleReferences,
  }) async {
    await ref
        .read(dataServiceProvider)
        .replyToAdviceRequest(
          adviceRequestId: adviceRequestId,
          message: message,
          bibleReferences: bibleReferences,
        );
    await _reload();
  }

  Future<void> close(String id) async {
    await ref.read(dataServiceProvider).closeAdviceRequest(id);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final adviceNotifierProvider =
    NotifierProvider<AdviceNotifier, AsyncValue<List<AdviceRequest>>>(
      AdviceNotifier.new,
    );


