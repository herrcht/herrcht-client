import 'package:flutter/material.dart';
import '../utils/gravatar_helper.dart';

class PlayerAvatar extends StatelessWidget {
  final String email;
  final String nickname;
  final double radius;

  const PlayerAvatar({
    super.key,
    required this.email,
    required this.nickname,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final initial = nickname.trim().isNotEmpty
        ? nickname.trim()[0].toUpperCase()
        : '?';

    final sizePx = (radius * 2 * 2).round(); // 2x para telas HiDPI
    final url = email.trim().isNotEmpty
        ? GravatarHelper.avatarUrl(email, size: sizePx)
        : null;

    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: url == null
          ? _buildFallback(context, initial)
          : ClipOval(
              child: Image.network(
                url,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildFallback(context, initial),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _buildFallback(context, initial);
                },
              ),
            ),
    );
  }

  Widget _buildFallback(BuildContext context, String initial) {
    return Text(
      initial,
      style: TextStyle(
        fontSize: radius * 0.85,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}