/// Admin Users Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ADMIN — Users
// ─────────────────────────────────────────────────────────────────────────────

final adminUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  return ref.read(dataServiceProvider).fetchAllUsers();
});

class AdminUsersNotifier
    extends Notifier<AsyncValue<List<UserModel>>> {
  @override
  AsyncValue<List<UserModel>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    try {
      final users = await ref.read(dataServiceProvider).fetchAllUsers();
      state = AsyncValue.data(users);
    } catch (e) {
      debugPrint('AdminUsersNotifier._reload: $e');
      state = AsyncValue.data([
        MockDataService.currentUser,
        MockDataService.adminUser,
      ]);
    }
  }

  Future<void> toggleRole({
    required String userId,
    required bool makeAdmin,
  }) async {
    await ref
        .read(dataServiceProvider)
        .toggleUserRole(userId: userId, makeAdmin: makeAdmin);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final adminUsersNotifierProvider =
    NotifierProvider<AdminUsersNotifier, AsyncValue<List<UserModel>>>(
      AdminUsersNotifier.new,
    );


