import 'dart:io';

enum UrlValidationIssue {
  emptyUrl,
  invalidFormat,
  insecurePublicHttp,
}

class InsecurePublicHttpException implements Exception {
  final String host;
  const InsecurePublicHttpException(this.host);

  @override
  String toString() =>
      'Unencrypted HTTP connections are not allowed for public hosts ($host) due to Man-in-the-Middle (MitM) risk. Use HTTPS.';
}

class ServerUrlPolicy {
  /// Verifica se o host pertence a loopback, faixa privada RFC 1918/4193/CGNAT,
  /// link-local ou nome de máquina interno (palavra única sem ponto, ex.: `herrcht-box`).
  static bool isLocalOrPrivateHost(String host) {
    final clean = host.trim().toLowerCase();
    if (clean.isEmpty) return false;

    if (clean == 'localhost' ||
        clean == '::1' ||
        clean.endsWith('.localhost') ||
        clean.endsWith('.local')) {
      return true;
    }

    // Nome de máquina de palavra única (sem pontos e sem ':') -> rede interna/mDNS
    if (!clean.contains('.') && !clean.contains(':')) {
      return true;
    }

    final parsedIp = InternetAddress.tryParse(clean);
    if (parsedIp != null) {
      if (parsedIp.isLoopback || parsedIp.isLinkLocal) {
        return true;
      }
      if (parsedIp.type == InternetAddressType.IPv4) {
        final b = parsedIp.rawAddress;
        // 10.0.0.0/8
        if (b[0] == 10) return true;
        // 172.16.0.0/12
        if (b[0] == 172 && (b[1] >= 16 && b[1] <= 31)) return true;
        // 192.168.0.0/16
        if (b[0] == 192 && b[1] == 168) return true;
        // 100.64.0.0/10 (CGNAT / Tailscale / WireGuard)
        if (b[0] == 100 && (b[1] >= 64 && b[1] <= 127)) return true;
      } else if (parsedIp.type == InternetAddressType.IPv6) {
        // Unique Local Address (fc00::/7)
        final firstByte = parsedIp.rawAddress[0];
        if ((firstByte & 0xfe) == 0xfc) return true;
      }
    }

    return false;
  }

  /// Normaliza e valida a URL conforme a política de segurança:
  /// - Hosts públicos exigem `https://` (e ganham `https://` se omitido).
  /// - Hosts locais/privados/single-label aceitam `http://` ou `https://`.
  /// - Lança [InsecurePublicHttpException] se `http://` for usado em host público.
  static String normalizeAndValidate(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('empty_url');
    }

    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }

    final lower = trimmed.toLowerCase();
    final hasHttp = lower.startsWith('http://');
    final hasHttps = lower.startsWith('https://');

    if (!hasHttp && !hasHttps) {
      final probe = Uri.tryParse('https://$trimmed');
      if (probe == null || probe.host.isEmpty) {
        throw const FormatException('invalid_url_format');
      }
      final defaultScheme =
          isLocalOrPrivateHost(probe.host) ? 'http' : 'https';
      trimmed = '$defaultScheme://$trimmed';
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const FormatException('invalid_url_format');
    }

    if (uri.scheme == 'http' && !isLocalOrPrivateHost(uri.host)) {
      throw InsecurePublicHttpException(uri.host);
    }

    return uri.toString();
  }
}