import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../widgets/player_avatar.dart';

class ProfileIdentityHeader extends StatelessWidget {
  final AppLocalizations l10n;
  final UserProfile profile;
  final bool editEnabled;
  final VoidCallback onEditNickname;

  const ProfileIdentityHeader({
    super.key,
    required this.l10n,
    required this.profile,
    required this.editEnabled,
    required this.onEditNickname,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PlayerAvatar(
          email: profile.email,
          nickname: profile.nickname,
          radius: 26,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tooltip(
                message: l10n.editNicknameTooltip,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: editEnabled ? onEditNickname : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 2,
                      horizontal: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            profile.nickname,
                            style: Theme.of(context).textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  profile.email.trim().isNotEmpty
                      ? profile.email
                      : l10n.emailNotProvidedLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              if (profile.email.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Text(
                    profile.emailVerified
                        ? l10n.emailVerifiedStatus
                        : l10n.emailNotVerifiedStatus,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
