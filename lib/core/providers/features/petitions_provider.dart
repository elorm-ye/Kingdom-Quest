/// Petitions Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PETITIONS
// ─────────────────────────────────────────────────────────────────────────────

class PetitionsNotifier
    extends Notifier<AsyncValue<List<Petition>>> {
  @override
  AsyncValue<List<Petition>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchPetitions(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('PetitionsNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.petitions);
    }
  }

  Future<void> submit({
    required String subject,
    required String description,
    required bool isAnonymous,
    required String displayName,
  }) async {
    final profile = await ref.read(currentUserModelProvider.future);
    final newMock = Petition(
      id: 'pet_${DateTime.now().millisecondsSinceEpoch}',
      userId: profile?.id ?? 'user_001',
      subject: subject,
      description: description,
      isAnonymous: isAnonymous,
      submitterName: isAnonymous ? null : displayName,
      anonymousDisplayName: isAnonymous
          ? (profile?.anonymousName ?? 'Anonymous Member')
          : null,
      status: PetitionStatus.pending,
      createdAt: DateTime.now(),
    );
    MockDataService.addPetition(newMock);

    try {
      await ref
          .read(dataServiceProvider)
          .submitPetition(
            subject: subject,
            description: description,
            isAnonymous: isAnonymous,
            displayName: displayName,
            churchId: profile?.churchId,
          );
    } catch (e) {
      debugPrint('PetitionsNotifier.submit: $e');
    }
    await _reload();
  }

  Future<void> updateStatus({
    required String id,
    required String status,
  }) async {
    await ref
        .read(dataServiceProvider)
        .updatePetitionStatus(petitionId: id, status: status);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final petitionsNotifierProvider =
    NotifierProvider<PetitionsNotifier, AsyncValue<List<Petition>>>(
      PetitionsNotifier.new,
    );


