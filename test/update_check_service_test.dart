import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/services/update_check_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  PackageInfo fakeInfo(String version, String buildNumber) => PackageInfo(
        appName: 'herrcht_client',
        packageName: 'herrcht_client',
        version: version,
        buildNumber: buildNumber,
      );

  test('compares semver and build numbers accurately', () {
    expect(
      UpdateCheckService.isRemoteNewer(
        localVersion: '0.1.0',
        localBuild: 1,
        remoteVersion: '0.2.0',
        remoteBuild: 1,
      ),
      isTrue,
    );
    expect(
      UpdateCheckService.isRemoteNewer(
        localVersion: '0.2.0',
        localBuild: 1,
        remoteVersion: '0.2.0',
        remoteBuild: 2,
      ),
      isTrue,
    );
    expect(
      UpdateCheckService.isRemoteNewer(
        localVersion: '0.2.0',
        localBuild: 2,
        remoteVersion: '0.2.0',
        remoteBuild: 2,
      ),
      isFalse,
    );
  });

  test('Web platform triggers reload when remote version is newer', () async {
    var reloaded = false;
    final mockHttp = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'app_name': 'herrcht_client',
          'version': '0.2.0',
          'build_number': '2',
          'package_name': 'herrcht_client',
        }),
        200,
      );
    });

    final service = UpdateCheckService(
      client: mockHttp,
      isWebOverride: true,
      onWebReloadOverride: () => reloaded = true,
      packageInfoLoaderOverride: () async => fakeInfo('0.1.0', '1'),
    );

    service.start(onNativeUpdateAvailable: (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    service.dispose();

    expect(reloaded, isTrue);
  });

  test('Native platform triggers modal callback once when remote version is newer',
      () async {
    RemoteVersionInfo? notified;
    final mockHttp = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'app_name': 'herrcht_client',
          'version': '0.2.0',
          'build_number': '2',
          'package_name': 'herrcht_client',
        }),
        200,
      );
    });

    final service = UpdateCheckService(
      client: mockHttp,
      isWebOverride: false,
      onWebReloadOverride: () {},
      packageInfoLoaderOverride: () async => fakeInfo('0.1.0', '1'),
    );

    service.start(onNativeUpdateAvailable: (remote, _) => notified = remote);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    service.dispose();

    expect(notified, isNotNull);
    expect(notified!.version, '0.2.0');
  });
}