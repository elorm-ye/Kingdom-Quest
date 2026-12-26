/// Supabase configuration.
/// Supply public client configuration at build time with --dart-define.
/// An unconfigured build can open the local demo without a bundled .env file.
library;

class SupabaseConfig {
  SupabaseConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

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
