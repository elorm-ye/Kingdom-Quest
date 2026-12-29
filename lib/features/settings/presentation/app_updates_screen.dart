import 'dart:io';

import 'package:flutter/material.dart';
import '../../../shared/services/app_update_service.dart';

class AppUpdatesScreen extends StatefulWidget {
  const AppUpdatesScreen({super.key});

  @override
  State<AppUpdatesScreen> createState() => _AppUpdatesScreenState();
}

class _AppUpdatesScreenState extends State<AppUpdatesScreen> {
  final _service = AppUpdateService.instance;
  UpdateCheck? _result;
  InstalledApp? _installed;
  bool _checking = true;
  bool _downloading = false;
  bool _installing = false;
  String? _error;
  double _progress = 0;
  HttpClient? _client;
  File? _verifiedFile;

  @override
  void initState() {
    super.initState();
    if (AppUpdateService.supported) {
      _check();
    } else {
      _checking = false;
    }
  }

  @override
  void dispose() {
    _client?.close(force: true);
    super.dispose();
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _error = null;
      _verifiedFile = null;
    });
    try {
      final local = await _service.installed();
      if (mounted) setState(() => _installed = local);
      final result = await _service.check();
      if (mounted) setState(() => _result = result);
    } catch (_) {
      if (mounted) {
        setState(() {
        _result = null;
        _error = 'Could not check for updates. Check your internet connection and try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _download(AppUpdate update) async {
    if (_downloading) return;
    setState(() {
      _downloading = true;
      _error = null;
      _progress = 0;
      _verifiedFile = null;
    });
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    _client = client;
    try {
      final file = await _service.download(update, (value) {
        if (mounted) setState(() => _progress = value);
      }, client: client);
      if (mounted) setState(() => _verifiedFile = file);
    } catch (_) {
      if (mounted) setState(() => _error = 'Download stopped or could not be verified. Try again.');
    } finally {
      client.close(force: true);
      _client = null;
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _install(AppUpdate update) async {
    final file = _verifiedFile;
    if (file == null || _installing) return;
    setState(() => _installing = true);
    try {
      if (!await _service.canInstall()) {
        if (!mounted) return;
        final allow = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Allow installation'),
            content: const Text('Android requires permission to install updates from Kingdom Quest. Enable it in Android settings, then return and tap Install update. You can disable it again afterwards.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Open settings')),
            ],
          ),
        );
        if (allow == true && mounted) await _service.openInstallSettings();
        return;
      }
      await _service.install(file, update);
    } catch (_) {
      if (mounted) setState(() => _error = 'Android could not verify or open the update. Your existing app and local data have not been removed.');
    } finally {
      if (mounted) setState(() => _installing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppUpdateService.supported) {
      return Scaffold(
        appBar: AppBar(title: const Text('App updates')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: Text('Public Android updates are only available for the demo build. Contact your app administrator for updates to a privately configured build.'),
        ),
      );
    }
    final result = _result;
    final update = result?.available;
    final compatible = result?.compatible ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('App updates')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_installed != null) Text('Installed: v${_installed!.version} (build ${_installed!.build})'),
          const SizedBox(height: 16),
          if (_checking) const Center(child: CircularProgressIndicator())
          else ...[
            if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            if (result != null && result.release == null)
              const Text('No verified in-app update has been published yet.'),
            if (result != null && result.release != null && update == null)
              const Text('You have the latest verified version.'),
            if (update != null) ...[
              Text('Version ${update.version} is available', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('${(update.size / (1024 * 1024)).toStringAsFixed(1)} MB'),
              if (update.notes.isNotEmpty) ...[const SizedBox(height: 12), Text(update.notes)],
              const SizedBox(height: 20),
              if (!compatible)
                const Text('This version uses a different signing key and cannot safely install over your current app. Do not uninstall or erase your data to update.'),
              if (compatible && _downloading) ...[
                LinearProgressIndicator(value: _progress),
                const SizedBox(height: 8),
                Text('${(_progress * 100).floor()}%'),
                OutlinedButton(onPressed: () => _client?.close(force: true), child: const Text('Cancel download')),
              ],
              if (compatible && !_downloading)
                FilledButton(
                  onPressed: _installing ? null : (_verifiedFile == null ? () => _download(update) : () => _install(update)),
                  child: Text(_verifiedFile == null ? 'Download update' : 'Install update'),
                ),
              if (compatible)
                const Text('Android will ask you before installing. Compatible updates can install in place without uninstalling the app.'),
            ],
            const SizedBox(height: 16),
            OutlinedButton(onPressed: _downloading || _installing ? null : _check, child: const Text('Check again')),
          ],
        ],
      ),
    );
  }
}
