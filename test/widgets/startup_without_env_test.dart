import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/core/providers/app_providers.dart';
import 'package:kingdom_quest/core/providers/features/bible_provider.dart';
import 'package:kingdom_quest/core/supabase/supabase_config.dart';
import 'package:kingdom_quest/features/auth/presentation/login_screen.dart';
import 'package:kingdom_quest/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app launches without a bundled .env or Supabase credentials', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    SharedPreferences.setMockInitialValues({});
    expect(SupabaseConfig.isConfigured, isFalse);

    final startup = app.main();
    await tester.pump();
    await startup;
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Demo Member'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginScreen)),
    );
    expect(container.read(isAuthenticatedProvider), isFalse);
    expect(container.read(dailyVerseProvider)['text'], isNotEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
