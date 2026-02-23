import 'package:flutter/material.dart';
import 'package:random_chat/models/join_request_model.dart';
import 'package:random_chat/theme/app_theme.dart';

class JoinRequestCard extends StatelessWidget {
  final JoinRequest request;
  final VoidCallback onAccept;
  final VoidCallback onDeny;

  const JoinRequestCard({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider, width: 1),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  _seedColor(request.avatarSeed),
                  _seedColor(request.avatarSeed).withOpacity(0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: AppTheme.neonPurple.withOpacity(0.4),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                request.username[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name + channel
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.username,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Wants to join ${request.channelName}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Deny button
          _ActionButton(
            icon: Icons.close,
            color: AppTheme.danger,
            onTap: onDeny,
          ),
          const SizedBox(width: 8),
          // Accept button
          _ActionButton(
            icon: Icons.check,
            color: AppTheme.success,
            onTap: onAccept,
          ),
        ],
      ),
    );
  }

  Color _seedColor(String seed) {
    final colors = [
      const Color(0xFF6B4EAA),
      const Color(0xFF1A6B8A),
      const Color(0xFF8A5C00),
      const Color(0xFF3B6B8A),
    ];
    return colors[seed.hashCode.abs() % colors.length];
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.18),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
