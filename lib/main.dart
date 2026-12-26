import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/supabase/supabase_config.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Lock orientation to portrait ─────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Load environment variables from .env ─────────────────────────────────
  await SupabaseConfig.loadEnv();

  // ── Initialise Supabase (skip if credentials are placeholders) ───────────
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      publishableKey: SupabaseConfig.supabasePublishableKey,
    );
  }

  runApp(const ProviderScope(child: KingdomQuestApp()));
}

class KingdomQuestApp extends ConsumerWidget {
  const KingdomQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeModeAsync = ref.watch(themeModeProvider);
    final colorThemeAsync = ref.watch(colorThemeProvider);
    final themeMode = themeModeAsync.value ?? ThemeMode.light;
    final colorTheme = colorThemeAsync.value ?? ColorThemeName.defaultTheme;

    return MaterialApp.router(
      title: 'Kingdom Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(colorTheme, isDark: false),
      darkTheme: AppTheme.getTheme(colorTheme, isDark: true),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

