/// Notifications Riverpod providers.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATIONS — Realtime via Supabase stream
// ─────────────────────────────────────────────────────────────────────────────

final notificationsStreamProvider = StreamProvider<List<AppNotification>>(
  (ref) {
    final ds = ref.watch(dataServiceProvider);
    return ds.notificationsStream().map((rows) {
      return rows
          .map(
            (m) => AppNotification(
              id: m['id'],
              userId: m['user_id'],
              type: m['type'],
              title: m['title'],
              body: m['body'],
              isRead: m['is_read'] as bool? ?? false,
              createdAt: DateTime.parse(m['created_at']),
            ),
          )
          .toList();
    }).handleError((_, _) {
      return MockDataService.notifications;
    });
  },
);

class NotificationsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> markRead(String id) async {
    await ref.read(dataServiceProvider).markNotificationRead(id);
  }

  Future<void> markAllRead() async {
    await ref.read(dataServiceProvider).markAllNotificationsRead();
  }
}

final notificationsNotifierProvider =
    NotifierProvider<NotificationsNotifier, AsyncValue<void>>(
      NotificationsNotifier.new,
    );


