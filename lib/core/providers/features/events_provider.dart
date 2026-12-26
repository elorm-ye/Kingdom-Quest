/// Events Riverpod providers.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/services/mock_data_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// EVENTS
// ─────────────────────────────────────────────────────────────────────────────

class EventsNotifier extends Notifier<AsyncValue<List<ChurchEvent>>> {
  @override
  AsyncValue<List<ChurchEvent>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchEvents(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('EventsNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.events);
    }
  }

  Future<void> toggleRegistration({
    required String eventId,
    required bool currentlyRegistered,
  }) async {
    MockDataService.toggleEventRegistration(eventId);
    try {
      await ref
          .read(dataServiceProvider)
          .toggleEventRegistration(
            eventId: eventId,
            currentlyRegistered: currentlyRegistered,
          );
    } catch (e) {
      debugPrint('EventsNotifier.toggleRegistration: $e');
    }
    await _reload();
  }

  Future<void> addEvent(ChurchEvent event) async {
    MockDataService.addEvent(event);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final eventsNotifierProvider =
    NotifierProvider<EventsNotifier, AsyncValue<List<ChurchEvent>>>(
      EventsNotifier.new,
    );

// ─────────────────────────────────────────────────────────────────────────────
// ANNOUNCEMENTS
// ─────────────────────────────────────────────────────────────────────────────

class AnnouncementsNotifier
    extends Notifier<AsyncValue<List<Announcement>>> {
  @override
  AsyncValue<List<Announcement>> build() {
    _reload();
    return const AsyncValue.loading();
  }

  Future<void> _reload() async {
    final profile = await ref.read(currentUserModelProvider.future);
    try {
      final items = await ref
          .read(dataServiceProvider)
          .fetchAnnouncements(churchId: profile?.churchId);
      state = AsyncValue.data(items);
    } catch (e) {
      debugPrint('AnnouncementsNotifier._reload: $e');
      state = AsyncValue.data(MockDataService.announcements);
    }
  }

  Future<void> addAnnouncement(Announcement announcement) async {
    MockDataService.addAnnouncement(announcement);
    await _reload();
  }

  Future<void> refresh() => _reload();
}

final announcementsNotifierProvider =
    NotifierProvider<AnnouncementsNotifier, AsyncValue<List<Announcement>>>(
      AnnouncementsNotifier.new,
    );


