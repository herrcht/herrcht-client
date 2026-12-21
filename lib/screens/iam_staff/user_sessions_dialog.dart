import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/api_problem.dart';
import '../../models/session_info.dart';
import '../../models/user_profile.dart';

class UserSessionsDialog extends StatefulWidget {
  final UserProfile user;
  final bool canRevoke;
  final Future<List<SessionInfo>> Function() loadSessions;
  final Future<RevokedSessionsResult> Function() revokeSessions;

  const UserSessionsDialog({
    super.key,
    required this.user,
    required this.canRevoke,
    required this.loadSessions,
    required this.revokeSessions,
  });

  @override
  State<UserSessionsDialog> createState() => _UserSessionsDialogState();
}

class _UserSessionsDialogState extends State<UserSessionsDialog> {
  late final Future<List<SessionInfo>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loadSessions();
  }

  Future<void> _revokeAll() async {
    final l10n = AppLocalizations.of(context);
    try {
      final res = await widget.revokeSessions();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sessionsRevokedOthersSnack(res.revokedCount)),
        ),
      );
    } on ApiProblem catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<SessionInfo>>(
      future: _future,
      builder: (ctx, snapshot) {
        return AlertDialog(
          title: Text(l10n.iamUserSessionsTitle(widget.user.nickname)),
          content: SizedBox(
            width: 420,
            child: snapshot.connectionState == ConnectionState.waiting
                ? const SizedBox(
                    height: 80,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : snapshot.hasError
                ? Text(
                    snapshot.error is ApiProblem
                        ? (snapshot.error as ApiProblem).displayMessage
                        : snapshot.error.toString(),
                  )
                : (snapshot.data == null || snapshot.data!.isEmpty)
                ? Text(l10n.sessionsEmptyMessage)
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: snapshot.data!.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, idx) {
                      final s = snapshot.data![idx];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          s.sessionId,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                        subtitle: Text(
                          '${l10n.sessionsLastAccessLabel}: ${s.lastAccessedTime.toLocal().toString().split('.').first}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            if (widget.canRevoke &&
                snapshot.hasData &&
                snapshot.data!.isNotEmpty)
              TextButton(
                onPressed: _revokeAll,
                child: Text(
                  l10n.iamRevokeAllUserSessionsAction,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.okButton),
            ),
          ],
        );
      },
    );
  }
}
