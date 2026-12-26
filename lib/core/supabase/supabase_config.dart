/// Supabase configuration.
/// Values are loaded from `.env` at runtime via flutter_dotenv.
/// Copy `.env` to `.env.local` (or set environment variables) and fill in
/// your Supabase project URL and publishable key from the dashboard.
library;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  SupabaseConfig._();

  /// Load environment variables from .env file. Call this before using Supabase.
  static Future<void> loadEnv() async {
    await dotenv.load(fileName: '.env');
  }

  // ── Supabase credentials (from .env) ────────────────────────────────────
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://your-project-ref.supabase.co';

  static String get supabasePublishableKey =>
      dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
      dotenv.env['SUPABASE_ANON_KEY'] ??
      'your-publishable-key-here';
  // ─────────────────────────────────────────────────────────────────────────

  /// Storage bucket for user avatars
  static const String avatarBucket = 'avatars';

  /// Storage bucket for inspiration media (images / videos)
  static const String inspirationBucket = 'inspiration-media';

  /// Storage bucket for sermon note images
  static const String sermonNotesBucket = 'sermon-notes';

  /// Storage bucket for meeting and Sunday photo feed
  static const String feedBucket = 'church-feed';

  /// Realtime channel names
  static const String forumChannel = 'forum-posts';
  static const String notificationsChannel = 'user-notifications';

  /// Default church ID used when a user hasn't joined a specific church
  static const String defaultChurchId = 'church_001';

  /// True when credentials look configured (not placeholders)
  static bool get isConfigured =>
      supabaseUrl.contains('supabase.co') &&
      !supabaseUrl.contains('your-project-ref') &&
      supabasePublishableKey.isNotEmpty &&
      !supabasePublishableKey.contains('your-');
}

