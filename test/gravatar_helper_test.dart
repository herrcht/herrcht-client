import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/utils/gravatar_helper.dart';

void main() {
  test('normalizes email before computing SHA-256 hash', () {
    final hashClean = GravatarHelper.sha256Email('imperador@herrcht.io');
    final hashDirty = GravatarHelper.sha256Email('  IMPERADOR@Herrcht.IO  ');

    expect(hashDirty, equals(hashClean));
    expect(hashClean.length, 64);

    final url = GravatarHelper.avatarUrl('  IMPERADOR@Herrcht.IO  ', size: 128);
    expect(
      url,
      equals('https://0.gravatar.com/avatar/$hashClean?s=128&d=404'),
    );
  });
}