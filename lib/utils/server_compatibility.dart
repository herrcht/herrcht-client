enum ServerCompatibilityStatus {
  experimental,
  compatible,
  outdatedServer,
  outdatedClient,
  unknown,
}

class ServerCompatibilityResult {
  final ServerCompatibilityStatus status;
  final String? serverVersion;
  final String minVersion;
  final String maxVersion;

  const ServerCompatibilityResult({
    required this.status,
    required this.serverVersion,
    required this.minVersion,
    required this.maxVersion,
  });

  bool get isAllowed =>
      status == ServerCompatibilityStatus.compatible ||
      status == ServerCompatibilityStatus.experimental;

  bool get isExperimental =>
      status == ServerCompatibilityStatus.experimental;
}

class ServerCompatibilityPolicy {
  static const int _wildcardUpperBound = 1 << 30;

  /// Faixa de versões de servidor suportadas por esta versão do cliente (0.3.x).
  static const String minSupportedServerVersion = '0.3.0';
  static const String maxSupportedServerVersion = '0.3.*';

  static ServerCompatibilityResult evaluate(
    String? rawVersion, {
    String minVersion = minSupportedServerVersion,
    String maxVersion = maxSupportedServerVersion,
  }) {
    if (rawVersion == null || rawVersion.trim().isEmpty) {
      return ServerCompatibilityResult(
        status: ServerCompatibilityStatus.unknown,
        serverVersion: null,
        minVersion: minVersion,
        maxVersion: maxVersion,
      );
    }

    final normalized = rawVersion.trim();
    if (normalized.toLowerCase() == 'dev') {
      return ServerCompatibilityResult(
        status: ServerCompatibilityStatus.experimental,
        serverVersion: 'dev',
        minVersion: minVersion,
        maxVersion: maxVersion,
      );
    }

    final clean = normalized.startsWith('v') || normalized.startsWith('V')
        ? normalized.substring(1)
        : normalized;

    final parsed = _tryParseSemver(clean);
    if (parsed == null) {
      return ServerCompatibilityResult(
        status: ServerCompatibilityStatus.unknown,
        serverVersion: normalized,
        minVersion: minVersion,
        maxVersion: maxVersion,
      );
    }

    final minParsed = _tryParseSemver(minVersion, allowPatchWildcard: true, wildcardIsUpper: false)!;
    final maxParsed = _tryParseSemver(maxVersion, allowPatchWildcard: true, wildcardIsUpper: true)!;

    if (_compareTuple(parsed, minParsed) < 0) {
      return ServerCompatibilityResult(
        status: ServerCompatibilityStatus.outdatedServer,
        serverVersion: clean,
        minVersion: minVersion,
        maxVersion: maxVersion,
      );
    }

    if (_compareTuple(parsed, maxParsed) > 0) {
      return ServerCompatibilityResult(
        status: ServerCompatibilityStatus.outdatedClient,
        serverVersion: clean,
        minVersion: minVersion,
        maxVersion: maxVersion,
      );
    }

    return ServerCompatibilityResult(
      status: ServerCompatibilityStatus.compatible,
      serverVersion: clean,
      minVersion: minVersion,
      maxVersion: maxVersion,
    );
  }

  static List<int>? _tryParseSemver(
    String version, {
    bool allowPatchWildcard = false,
    bool wildcardIsUpper = false,
  }) {
    final core = version.split('+')[0].split('-')[0].trim();
    final parts = core.split('.');
    if (parts.isEmpty || parts.length > 3) return null;

    final nums = <int>[];
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i].trim();
      if (allowPatchWildcard && i == 2 && p == '*') {
        nums.add(wildcardIsUpper ? _wildcardUpperBound : 0);
        continue;
      }
      final n = int.tryParse(p);
      if (n == null || n < 0) return null;
      nums.add(n);
    }
    while (nums.length < 3) {
      nums.add(0);
    }
    return nums;
  }

  static int _compareTuple(List<int> a, List<int> b) {
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  }
}