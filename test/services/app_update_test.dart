import 'package:kingdom_quest/shared/services/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final certificate = List.filled(64, 'a').join();
  final manifest = <String, dynamic>{
    'schema': 1, 'version': '1.3.0', 'build': 14, 'size': 1000,
    'sha256': List.filled(64, 'b').join(), 'certificate': certificate,
  };
  AppUpdate parse([Map<String, dynamic>? data, String tag = 'android-1.3.0-preview.14']) =>
      AppUpdate.parse(data ?? manifest, tag, 'Changes');

  test('newer build and matching certificate allow update', () {
    final update = parse();
    expect(update.isNewerThan(InstalledApp('1.2.0', 12, certificate)), isTrue);
    expect(update.isCompatibleWith(InstalledApp('1.2.0', 12, certificate)), isTrue);
    expect(update.download.toString(), 'https://github.com/elorm-ye/Kingdom-Quest/releases/download/android-1.3.0-preview.14/kingdom-quest.apk');
  });
  test('same build, downgrade and mismatched signature are rejected', () {
    final update = parse();
    expect(update.isNewerThan(InstalledApp('1.3.0', 14, certificate)), isFalse);
    expect(update.isNewerThan(InstalledApp('1.4.0', 15, certificate)), isFalse);
    expect(update.isCompatibleWith(const InstalledApp('1.2.0', 12, 'wrong')), isFalse);
  });
  test('invalid metadata or misplaced tag throws', () {
    for (final change in [
      {'schema': 2}, {'build': 0}, {'build': '14'}, {'size': 999999999},
      {'sha256': 'invalid'}, {'certificate': ''}, {'version': '../bad'}
    ]) {
      expect(() => parse({...manifest, ...change}), throwsFormatException);
    }
    expect(() => parse(manifest, 'android-1.3.0-preview.99'), throwsFormatException);
  });
  test('redirects must be HTTPS and on official GitHub asset hosts', () {
    for (final url in [
      'https://github.com/elorm-ye/Kingdom-Quest',
      'https://api.github.com/repos/elorm-ye/Kingdom-Quest',
      'https://release-assets.githubusercontent.com/file',
    ]) {
      expect(AppUpdateService.allowedDownloadUri(Uri.parse(url)), isTrue);
    }
    for (final url in [
      'http://github.com/download', 'https://github.com.evil.test/file',
      'https://github.com:444/file', 'https://secret@github.com/download',
    ]) {
      expect(AppUpdateService.allowedDownloadUri(Uri.parse(url)), isFalse);
    }
  });
}
