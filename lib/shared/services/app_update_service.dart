import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/supabase/supabase_config.dart';

const _repository = 'elorm-ye/Kingdom-Quest';
const _apkName = 'kingdom-quest.apk';
const _manifestName = 'update.json';
const _maxApkSize = 250 * 1024 * 1024;
final _hex256 = RegExp(r'^[0-9a-f]{64}$');

class InstalledApp {
  final String version;
  final int build;
  final String certificate;
  const InstalledApp(this.version, this.build, this.certificate);
}

class AppUpdate {
  final String version;
  final int build;
  final int size;
  final String sha256;
  final String certificate;
  final Uri download;
  final String notes;

  const AppUpdate({
    required this.version, required this.build, required this.size,
    required this.sha256, required this.certificate, required this.download,
    required this.notes,
  });

  static AppUpdate parse(Map<String, dynamic> data, String tag, String notes) {
    final version = data['version'];
    final build = data['build'];
    final size = data['size'];
    final digest = data['sha256'];
    final cert = data['certificate'];
    if (data['schema'] != 1 ||
        version is! String || !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version) ||
        build is! int || build <= 0 || build > 2100000000 ||
        tag != 'android-$version-preview.$build' ||
        size is! int || size <= 0 || size > _maxApkSize ||
        digest is! String || !_hex256.hasMatch(digest) ||
        cert is! String || !_hex256.hasMatch(cert)) {
      throw const FormatException('Invalid update metadata');
    }
    return AppUpdate(
      version: version, build: build, size: size,
      sha256: digest, certificate: cert,
      download: Uri.https('github.com', '/$_repository/releases/download/$tag/$_apkName'),
      notes: notes,
    );
  }

  bool isNewerThan(InstalledApp installed) => build > installed.build;
  bool isCompatibleWith(InstalledApp installed) =>
      certificate == installed.certificate;
}

class UpdateCheck {
  final InstalledApp installed;
  final AppUpdate? release;
  const UpdateCheck(this.installed, this.release);
  AppUpdate? get available =>
      release != null && release!.isNewerThan(installed) ? release : null;
  bool get compatible => available?.isCompatibleWith(installed) ?? false;
}

class AppUpdateService {
  AppUpdateService._();
  static final instance = AppUpdateService._();
  static const _channel = MethodChannel('kingdom_quest/update');
  static const _lastCheck = 'app_update_last_check';
  Future<UpdateCheck>? _checking;

  Future<InstalledApp> installed() async {
    final info = await _channel.invokeMapMethod<String, dynamic>('installed');
    if (info == null || info['version'] is! String || info['build'] is! int ||
        info['certificate'] is! String || !_hex256.hasMatch(info['certificate'] as String)) {
      throw const FormatException('Installed app identity is unavailable');
    }
    return InstalledApp(info['version'] as String, info['build'] as int, info['certificate'] as String);
  }

  // Official GitHub APKs are offline demo builds. A privately configured
  // backend APK must never be replaced with a public demo update.
  static bool get supported => !kIsWeb && Platform.isAndroid &&
      SupabaseConfig.supabaseUrl.isEmpty && SupabaseConfig.supabasePublishableKey.isEmpty;

  Future<UpdateCheck?> automaticCheck() async {
    if (!supported) return null;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final last = prefs.getInt(_lastCheck) ?? 0;
    if (last <= now && now - last < const Duration(hours: 24).inMilliseconds) return null;
    // Limit even failed checks; all manual checks remain available.
    await prefs.setInt(_lastCheck, now);
    return check();
  }

  Future<UpdateCheck> check() async {
    if (!supported) {
      throw const FormatException('Updates are unavailable for this build');
    }
    if (_checking != null) return _checking!;
    final future = _check();
    _checking = future;
    try {
      return await future;
    } finally {
      _checking = null;
    }
  }

  Future<UpdateCheck> _check() async {
    final local = await installed();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final response = await _get(client, Uri.https('api.github.com', '/repos/$_repository/releases/latest'));
      if (response.statusCode == HttpStatus.notFound) return UpdateCheck(local, null);
      if (response.statusCode != HttpStatus.ok) throw const HttpException('Release check failed');
      final data = jsonDecode(await _readText(response, 512 * 1024));
      if (data is! Map<String, dynamic> || data['draft'] == true) {
        throw const FormatException('Invalid release response');
      }
      final tag = data['tag_name'];
      final assets = data['assets'];
      if (tag is! String || !RegExp(r'^android-\d+\.\d+\.\d+-preview\.\d+$').hasMatch(tag) ||
          assets is! List) return UpdateCheck(local, null);
      bool hasAsset(String name) =>
          assets.any((a) => a is Map && a['name'] == name && a['state'] == 'uploaded');
      if (!hasAsset(_manifestName) || !hasAsset(_apkName)) return UpdateCheck(local, null);
      final metadata = await _get(client, Uri.https('github.com', '/$_repository/releases/download/$tag/$_manifestName'));
      if (metadata.statusCode != HttpStatus.ok) throw const HttpException('Update metadata unavailable');
      final manifest = jsonDecode(await _readText(metadata, 8192));
      if (manifest is! Map<String, dynamic>) throw const FormatException('Invalid update manifest');
      final notes = data['body'] is String ? data['body'] as String : '';
      return UpdateCheck(local, AppUpdate.parse(manifest, tag, notes.length > 4000 ? notes.substring(0, 4000) : notes));
    } finally {
      client.close(force: true);
    }
  }

  Future<File> download(AppUpdate update, void Function(double) onProgress,
      {required HttpClient client}) async {
    if (!supported) throw const FormatException('Updates are unavailable for this build');
    final local = await installed();
    if (!update.isNewerThan(local) || !update.isCompatibleWith(local)) {
      throw const FormatException('This APK cannot safely update the installed app');
    }
    final cache = await getTemporaryDirectory();
    final dir = Directory('${cache.path}/updates');
    await dir.create(recursive: true);
    await for (final entry in dir.list(followLinks: false)) {
      if (entry is File && !entry.path.endsWith('/kingdom-quest-${update.build}.apk')) {
        await entry.delete();
      }
    }
    final file = File('${dir.path}/kingdom-quest-${update.build}.apk');
    final partial = File('${file.path}.part');
    if (await partial.exists()) await partial.delete();
    if (await file.exists()) {
      if (await file.length() == update.size &&
          (await sha256.bind(file.openRead()).first).toString() == update.sha256) {
        onProgress(1);
        return file;
      }
      await file.delete();
    }
    final response = await _get(client, update.download);
    if (response.statusCode != HttpStatus.ok) throw const HttpException('APK download failed');
    if (response.contentLength != -1 && response.contentLength != update.size) {
      throw const FormatException('Unexpected download size');
    }
    final sink = partial.openWrite();
    var received = 0;
    try {
      try {
        await for (final chunk in response.timeout(const Duration(seconds: 30))) {
          received += chunk.length;
          if (received > update.size) throw const FormatException('Download size exceeded');
          sink.add(chunk);
          onProgress(received / update.size);
        }
      } finally {
        await sink.close();
      }
      final digest = await sha256.bind(partial.openRead()).first;
      if (received != update.size || digest.toString() != update.sha256) {
        throw const FormatException('APK integrity check failed');
      }
      return await partial.rename(file.path);
    } catch (_) {
      if (await partial.exists()) await partial.delete();
      rethrow;
    }
  }

  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;
  Future<void> openInstallSettings() async =>
      _channel.invokeMethod<void>('openInstallSettings');
  Future<void> install(File file, AppUpdate update) async =>
      _channel.invokeMethod<void>('install', {
        'path': file.path, 'build': update.build, 'certificate': update.certificate,
      });

  static bool allowedDownloadUri(Uri uri) =>
      uri.scheme == 'https' && uri.port == 443 && uri.userInfo.isEmpty &&
      const {'api.github.com', 'github.com', 'objects.githubusercontent.com',
        'release-assets.githubusercontent.com'}.contains(uri.host);

  Future<HttpClientResponse> _get(HttpClient client, Uri uri) async {
    for (var redirects = 0; redirects <= 5; redirects++) {
      if (!allowedDownloadUri(uri)) throw const FormatException('Unsafe update URL');
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 15));
      request.followRedirects = false;
      request.headers.set(HttpHeaders.userAgentHeader, 'KingdomQuest-Android-Update');
      request.headers.set(HttpHeaders.acceptHeader, '*/*');
      final response = await request.close().timeout(const Duration(seconds: 30));
      if (!response.isRedirect) return response;
      final location = response.headers.value(HttpHeaders.locationHeader);
      if (location == null) throw const FormatException('Missing update redirect');
      uri = uri.resolve(location);
      await response.drain<void>().timeout(const Duration(seconds: 15));
    }
    throw const HttpException('Too many download redirects');
  }

  Future<String> _readText(HttpClientResponse response, int limit) async {
    final bytes = <int>[];
    await for (final chunk in response.timeout(const Duration(seconds: 15))) {
      if (bytes.length + chunk.length > limit) throw const FormatException('Update metadata too large');
      bytes.addAll(chunk);
    }
    return utf8.decode(bytes);
  }
}
