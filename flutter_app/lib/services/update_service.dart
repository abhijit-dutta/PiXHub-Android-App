import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../config/env.dart';

class AppUpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String apkDownloadUrl;
  final String apkFileName;
  final String htmlUrl;

  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    required this.apkDownloadUrl,
    required this.apkFileName,
    required this.htmlUrl,
  });
}

class UpdateCheckResult {
  final bool supported;
  final bool configured;
  final String currentVersion;
  final AppUpdateInfo? update;
  final String? message;

  const UpdateCheckResult({
    required this.supported,
    required this.configured,
    required this.currentVersion,
    this.update,
    this.message,
  });
}

class PiXUpdateService {
  static String get _repo => AppEnv.githubRepo.trim();

  static Future<String> getCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return '1.0.0';
    }
  }

  /// Compares two semantic version strings (`v1.2.3` vs `1.2.0`).
  static bool isNewerVersion(String latestRaw, String currentRaw) {
    List<int> parse(String v) => v
        .trim()
        .replaceFirst(RegExp(r'^v', caseSensitive: false), '')
        .split('+')
        .first
        .split('-')
        .first
        .split('.')
        .map((p) => int.tryParse(p) ?? 0)
        .toList();

    final a = parse(latestRaw);
    final b = parse(currentRaw);
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av > bv) return true;
      if (av < bv) return false;
    }
    return false;
  }

  static Future<UpdateCheckResult> checkForUpdate() async {
    final current = await getCurrentVersion();

    if (kIsWeb) {
      return UpdateCheckResult(
        supported: false,
        configured: _repo.isNotEmpty,
        currentVersion: current,
        message: 'In-app APK updates run on the installed Android app.',
      );
    }

    if (_repo.isEmpty || !_repo.contains('/')) {
      return UpdateCheckResult(
        supported: true,
        configured: false,
        currentVersion: current,
        message: 'Release repo not configured yet. Build via GitHub Actions to enable auto-updates.',
      );
    }

    try {
      final res = await http.get(
        Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
        headers: const {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 404) {
        return UpdateCheckResult(
          supported: true,
          configured: true,
          currentVersion: current,
          message: 'No GitHub releases published yet.',
        );
      }

      if (res.statusCode != 200) {
        return UpdateCheckResult(
          supported: true,
          configured: true,
          currentVersion: current,
          message: 'Could not check updates (HTTP ${res.statusCode}).',
        );
      }

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final tag = (json['tag_name'] ?? '').toString().trim();
      final notes = (json['body'] ?? 'Bug fixes and improvements.').toString().trim();
      final htmlUrl = (json['html_url'] ?? 'https://github.com/$_repo/releases').toString();
      final assets = (json['assets'] as List?)?.whereType<Map<String, dynamic>>() ?? const [];

      Map<String, dynamic>? apkAsset;
      for (final a in assets) {
        final name = (a['name'] ?? '').toString().toLowerCase();
        if (name.endsWith('.apk')) {
          apkAsset = a;
          break;
        }
      }

      if (tag.isEmpty || !isNewerVersion(tag, current) || apkAsset == null) {
        return UpdateCheckResult(
          supported: true,
          configured: true,
          currentVersion: current,
          message: 'You are on the latest version ($current).',
        );
      }

      return UpdateCheckResult(
        supported: true,
        configured: true,
        currentVersion: current,
        update: AppUpdateInfo(
          currentVersion: current,
          latestVersion: tag.replaceFirst(RegExp(r'^v', caseSensitive: false), ''),
          releaseNotes: notes.isEmpty ? 'Latest PiXHub improvements and fixes.' : notes,
          apkDownloadUrl: (apkAsset['browser_download_url'] ?? '').toString(),
          apkFileName: (apkAsset['name'] ?? 'PiXHub-update.apk').toString(),
          htmlUrl: htmlUrl,
        ),
      );
    } catch (e) {
      return UpdateCheckResult(
        supported: true,
        configured: true,
        currentVersion: current,
        message: 'Update check failed: $e',
      );
    }
  }

  /// Downloads the APK with progress (0.0 -> 1.0) and opens Android's installer.
  static Future<String?> downloadAndInstallApk(
    AppUpdateInfo info, {
    required void Function(double progress) onProgress,
  }) async {
    if (kIsWeb) return 'APK install is only supported on Android.';

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(info.apkDownloadUrl));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        return 'Download failed (HTTP ${response.statusCode}).';
      }

      final totalBytes = response.contentLength ?? 0;
      final dir = await getTemporaryDirectory();
      final apkFile = File('${dir.path}/${info.apkFileName}');
      if (await apkFile.exists()) {
        await apkFile.delete();
      }

      final sink = apkFile.openWrite();
      var received = 0;

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0) {
          onProgress((received / totalBytes).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      await sink.close();
      onProgress(1.0);

      final result = await OpenFilex.open(
        apkFile.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done) {
        return 'Downloaded to device, but installer could not open: ${result.message}';
      }
      return null;
    } catch (e) {
      return 'Download error: $e';
    } finally {
      client.close();
    }
  }
}
