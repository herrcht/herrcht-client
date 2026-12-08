import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import '../utils/web_reloader.dart';

class RemoteVersionInfo {
  final String appName;
  final String version;
  final int buildNumber;
  final String packageName;

  const RemoteVersionInfo({
    required this.appName,
    required this.version,
    required this.buildNumber,
    required this.packageName,
  });

  factory RemoteVersionInfo.fromJson(Map<String, dynamic> json) {
    final rawBuild = json['build_number']?.toString() ?? '0';
    return RemoteVersionInfo(
      appName: (json['app_name'] as String?) ?? 'herrcht_client',
      version: (json['version'] as String?) ?? '0.0.0',
      buildNumber: int.tryParse(rawBuild) ?? 0,
      packageName: (json['package_name'] as String?) ?? 'herrcht_client',
    );
  }
}

class UpdateCheckService {
  static const String defaultVersionUrl = String.fromEnvironment(
    'VERSION_CHECK_URL',
    defaultValue: 'https://herrcht.github.io/herrcht-client/version.json',
  );

  static const String releasesUrl =
      'https://github.com/herrcht/herrcht-client/releases';

  final http.Client _client;
  final String versionUrl;
  final bool isWebPlatform;
  final VoidCallback onWebReload;
  final Future<PackageInfo> Function() packageInfoLoader;

  Timer? _webPollingTimer;
  bool _nativeChecked = false;

  UpdateCheckService({
    http.Client? client,
    this.versionUrl = defaultVersionUrl,
    bool? isWebOverride,
    VoidCallback? onWebReloadOverride,
    Future<PackageInfo> Function()? packageInfoLoaderOverride,
  })  : _client = client ?? http.Client(),
        isWebPlatform = isWebOverride ?? kIsWeb,
        onWebReload = onWebReloadOverride ?? reloadWebPage,
        packageInfoLoader =
            packageInfoLoaderOverride ?? PackageInfo.fromPlatform;

  /// Inicia a verificação conforme a plataforma:
  /// - Web: verifica periodicamente e recarrega a página se houver versão mais nova.
  /// - Nativo (Linux/Windows/Mobile): verifica uma única vez ao abrir o app e
  ///   aciona [onNativeUpdateAvailable] para exibir o modal.
  void start({
    required void Function(RemoteVersionInfo remote, String currentVersion)
        onNativeUpdateAvailable,
    Duration webCheckInterval = const Duration(minutes: 5),
  }) {
    if (isWebPlatform) {
      unawaited(_checkForWeb());
      _webPollingTimer?.cancel();
      _webPollingTimer = Timer.periodic(
        webCheckInterval,
        (_) => unawaited(_checkForWeb()),
      );
    } else if (!_nativeChecked) {
      _nativeChecked = true;
      unawaited(_checkForNative(onNativeUpdateAvailable));
    }
  }

  void dispose() {
    _webPollingTimer?.cancel();
  }

  Future<void> _checkForWeb() async {
    try {
      final result = await checkOnce();
      if (result != null) {
        onWebReload();
      }
    } catch (_) {
      // Falha silenciosa em caso de offline/rede instável.
    }
  }

  Future<void> _checkForNative(
    void Function(RemoteVersionInfo remote, String currentVersion)
        onNativeUpdateAvailable,
  ) async {
    try {
      final local = await packageInfoLoader();
      final remote = await checkOnce(localInfo: local);
      if (remote != null) {
        onNativeUpdateAvailable(remote, local.version);
      }
    } catch (_) {
      // Falha silenciosa em caso de offline/rede instável.
    }
  }

  /// Retorna [RemoteVersionInfo] apenas se a versão remota for estritamente
  /// superior à local; caso contrário retorna `null`.
  Future<RemoteVersionInfo?> checkOnce({PackageInfo? localInfo}) async {
    final local = localInfo ?? await packageInfoLoader();
    final cacheBuster = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse(versionUrl).replace(
      queryParameters: {'t': cacheBuster.toString()},
    );

    final response = await _client.get(
      uri,
      headers: const {
        'Accept': 'application/json',
        'Cache-Control': 'no-cache',
      },
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) return null;

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) return null;

    final remote = RemoteVersionInfo.fromJson(decoded);
    final localBuild = int.tryParse(local.buildNumber) ?? 0;

    if (isRemoteNewer(
      localVersion: local.version,
      localBuild: localBuild,
      remoteVersion: remote.version,
      remoteBuild: remote.buildNumber,
    )) {
      return remote;
    }
    return null;
  }

  @visibleForTesting
  static bool isRemoteNewer({
    required String localVersion,
    required int localBuild,
    required String remoteVersion,
    required int remoteBuild,
  }) {
    final semverCmp = _compareSemver(remoteVersion, localVersion);
    if (semverCmp > 0) return true;
    if (semverCmp < 0) return false;
    return remoteBuild > localBuild;
  }

  static int _compareSemver(String a, String b) {
    final partsA = a
        .split('+')[0]
        .split('-')[0]
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final partsB = b
        .split('+')[0]
        .split('-')[0]
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();

    final maxLen =
        partsA.length > partsB.length ? partsA.length : partsB.length;
    for (var i = 0; i < maxLen; i++) {
      final valA = i < partsA.length ? partsA[i] : 0;
      final valB = i < partsB.length ? partsB[i] : 0;
      if (valA != valB) return valA.compareTo(valB);
    }
    return 0;
  }
}