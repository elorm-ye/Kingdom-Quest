/// Prayer Requests Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PRAYER REQUESTS
// ─────────────────────────────────────────────────────────────────────────────

final prayerRequestsProvider = FutureProvider<List<PrayerRequest>>((ref) async {
  try {
    final profile = await ref.watch(currentUserModelProvider.future);
    return await ref
        .read(dataServiceProvider)
        .fetchPrayerRequests(churchId: profile?.churchId);
  } catch (e) {
    debugPrint('PrayerRequestsProvider.fetch: $e');
    return MockDataService.prayerRequests;
  }
});

class PrayerRequestsNotifier
    extends Notifier<AsyncValue<List<PrayerRequest>>> {
  @override
  AsyncValue<List<PrayerRequest>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchPrayerRequests(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('PrayerRequestsNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.prayerRequests);
    }
  }

  Future<void> submit({
    required String title,
    required String description,
    required String category,
    required bool isAnonymous,
    required String displayName,
  }) async {
    final profile = await ref.read(currentUserModelProvider.future);
    final catEnum = PrayerCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == category.toLowerCase(),
      orElse: () => PrayerCategory.other,
    );
    final newMock = PrayerRequest(
      id: 'pr_${DateTime.now().millisecondsSinceEpoch}',
      userId: profile?.id ?? 'user_001',
      title: title,
      description: description,
      category: catEnum,
      isAnonymous: isAnonymous,
      submitterName: isAnonymous ? null : displayName,
      anonymousDisplayName: isAnonymous
          ? (profile?.anonymousName ?? 'Anonymous Member')
          : null,
      status: PrayerStatus.pending,
      createdAt: DateTime.now(),
    );
    MockDataService.addPrayerRequest(newMock);

    try {
      await ref
          .read(dataServiceProvider)
          .submitPrayerRequest(
            title: title,
            description: description,
            category: category,
            isAnonymous: isAnonymous,
            displayName: displayName,
            churchId: profile?.churchId,
          );
    } catch (e) {
      debugPrint('PrayerRequestsNotifier.submit: $e');
    }
    await _reload();
  }

  Future<void> reply({
    required String prayerRequestId,
    required String message,
  }) async {
    await ref
        .read(dataServiceProvider)
        .replyToPrayerRequest(
          prayerRequestId: prayerRequestId,
          message: message,
        );
    await _reload();
  }

  Future<void> markAnswered(String id) async {
    await ref.read(dataServiceProvider).markPrayerAnswered(id);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final prayerRequestsNotifierProvider =
    NotifierProvider<PrayerRequestsNotifier, AsyncValue<List<PrayerRequest>>>(
      PrayerRequestsNotifier.new,
    );


