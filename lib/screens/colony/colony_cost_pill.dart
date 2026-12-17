import 'package:flutter/material.dart';

class ColonyCostPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool affordable;

  const ColonyCostPill({
    super.key,
    required this.icon,
    required this.label,
    required this.affordable,
  });

  @override
  Widget build(BuildContext context) {
    final color = affordable ? null : Colors.redAccent;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: affordable ? FontWeight.normal : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
