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

  String get fullVersionTag =>
      buildNumber > 0 ? '$version+$buildNumber' : version;

  factory RemoteVersionInfo.fromJson(Map<String, dynamic> json) {
    final rawVersion = (json['version'] as String? ?? '0.0.0').trim();
    final versionParts = rawVersion.split('+');
    final cleanVersion = versionParts.first;
    final inlineBuild =
        versionParts.length > 1 ? int.tryParse(versionParts[1]) : null;

    final rawBuild = json['build_number']?.toString().trim();
    final parsedBuild = (rawBuild != null && rawBuild.isNotEmpty)
        ? int.tryParse(rawBuild)
        : null;

    return RemoteVersionInfo(
      appName: (json['app_name'] as String?) ?? 'herrcht_client',
      version: cleanVersion.isEmpty ? '0.0.0' : cleanVersion,
      buildNumber: parsedBuild ?? inlineBuild ?? 0,
      packageName: (json['package_name'] as String?) ?? 'herrcht_client',
    );
  }
}

typedef NativeUpdateCallback = void Function(
  RemoteVersionInfo remote,
  String currentVersion,
);

typedef WebUpdateAvailableCallback = void Function(
  RemoteVersionInfo remote,
  String currentVersion,
  VoidCallback triggerReload,
);

class UpdateCheckService {
  static const String defaultVersionUrl = String.fromEnvironment(
    'VERSION_CHECK_URL',
    defaultValue: 'https://herrcht-client.fgd-sys.site/version.json',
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
  bool _inFlight = false;
  PackageInfo? _cachedLocalInfo;
  String? _lastTriggeredWebTag;
  WebUpdateAvailableCallback? _onWebUpdateAvailable;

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

  void start({
    required NativeUpdateCallback onNativeUpdateAvailable,
    WebUpdateAvailableCallback? onWebUpdateAvailable,
    Duration webCheckInterval = const Duration(minutes: 5),
  }) {
    _onWebUpdateAvailable = onWebUpdateAvailable;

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

  Future<PackageInfo> _getLocalInfo() async {
    return _cachedLocalInfo ??= await packageInfoLoader();
  }

  Future<void> _checkForWeb() async {
    if (_inFlight) return;
    _inFlight = true;
    try {
      final local = await _getLocalInfo();
      final result = await checkOnce(localInfo: local);
      if (result != null && _lastTriggeredWebTag != result.fullVersionTag) {
        _lastTriggeredWebTag = result.fullVersionTag;
        final callback = _onWebUpdateAvailable;
        if (callback != null) {
          callback(result, local.version, onWebReload);
        } else {
          onWebReload();
        }
      }
    } catch (_) {
      // Falha silenciosa em caso de offline/rede instável.
    } finally {
      _inFlight = false;
    }
  }

  Future<void> _checkForNative(
    NativeUpdateCallback onNativeUpdateAvailable,
  ) async {
    if (_inFlight) return;
    _inFlight = true;
    try {
      final local = await _getLocalInfo();
      final remote = await checkOnce(localInfo: local);
      if (remote != null) {
        onNativeUpdateAvailable(remote, local.version);
      }
    } catch (_) {
      // Falha silenciosa em caso de offline/rede instável.
    } finally {
      _inFlight = false;
    }
  }

  Future<RemoteVersionInfo?> checkOnce({PackageInfo? localInfo}) async {
    final local = localInfo ?? await _getLocalInfo();
    final cacheBuster = DateTime.now().millisecondsSinceEpoch;
    final baseUri = Uri.parse(versionUrl);
    final uri = baseUri.replace(
      queryParameters: {
        ...baseUri.queryParameters,
        't': cacheBuster.toString(),
      },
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
    final noBuildA = a.split('+')[0].trim();
    final noBuildB = b.split('+')[0].trim();

    final splitPreA = noBuildA.split('-');
    final splitPreB = noBuildB.split('-');

    final partsA =
        splitPreA[0].split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final partsB =
        splitPreB[0].split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final maxLen =
        partsA.length > partsB.length ? partsA.length : partsB.length;
    for (var i = 0; i < maxLen; i++) {
      final valA = i < partsA.length ? partsA[i] : 0;
      final valB = i < partsB.length ? partsB[i] : 0;
      if (valA != valB) return valA.compareTo(valB);
    }

    // SemVer: versão estável (sem '-') é maior que pre-release (com '-')
    final preA = splitPreA.length > 1 ? splitPreA.sublist(1).join('-') : '';
    final preB = splitPreB.length > 1 ? splitPreB.sublist(1).join('-') : '';
    if (preA.isEmpty && preB.isNotEmpty) return 1;
    if (preA.isNotEmpty && preB.isEmpty) return -1;
    return preA.compareTo(preB);
  }
}