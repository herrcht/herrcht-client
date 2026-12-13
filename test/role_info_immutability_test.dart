import 'package:flutter_test/flutter_test.dart';
import 'package:herrcht_client/models/role_info.dart';
import 'package:herrcht_client/models/user_profile.dart';

RoleInfo _role(String code, {bool system = false}) => RoleInfo(
  id: code,
  code: code,
  name: code,
  system: system,
  priority: 10,
  permissions: const [],
);

void main() {
  test('core roles cannot be edited even if marked as custom', () {
    for (final code in ['ADMIN', 'MODERATOR', 'PLAYER']) {
      expect(_role(code).isImmutable, isTrue);
    }
  });

  test('custom roles can be edited and system roles cannot', () {
    expect(_role('COLONY_HELPER').isImmutable, isFalse);
    expect(_role('COLONY_HELPER', system: true).isImmutable, isTrue);
  });

  test('IAM visibility permission is independent from moderation access', () {
    const user = UserProfile(
      id: '1', nickname: 'Admin', email: 'admin@example.com',
      permissions: ['ROLE_VIEW'],
    );
    const player = UserProfile(
      id: '2', nickname: 'Player', email: 'player@example.com',
    );

    expect(user.hasAnyIamStaffAccess, isTrue);
    expect(user.hasAnyModerationAccess, isFalse);
    expect(player.hasAnyIamStaffAccess, isFalse);
  });
}
