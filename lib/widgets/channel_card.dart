import 'package:flutter/material.dart';
import 'package:random_chat/models/channel_model.dart';
import 'package:random_chat/theme/app_theme.dart';

class ChannelCard extends StatelessWidget {
  final Channel channel;
  final VoidCallback onJoin;

  const ChannelCard({super.key, required this.channel, required this.onJoin});

  Color get _statusColor {
    switch (channel.status) {
      case ChannelStatus.activeNow:
        return AppTheme.activeNow;
      case ChannelStatus.quiet:
        return AppTheme.electricBlue;
      case ChannelStatus.hotTopic:
        return AppTheme.hotTopic;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = channel.status == ChannelStatus.activeNow;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: isActive
            ? Border.all(color: AppTheme.activeNow.withOpacity(0.3), width: 1)
            : null,
      ),
      child: Stack(
        children: [
          // Faded category icon watermark
          Positioned(
            right: 12,
            top: 8,
            child: Text(
              _categoryIcon,
              style: TextStyle(
                fontSize: 44,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status badge + distance
                Row(
                  children: [
                    _StatusBadge(
                      emoji: channel.statusEmoji,
                      label: channel.statusLabel,
                      color: _statusColor,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppTheme.divider.withOpacity(0.6)),
                      ),
                      child: Text(
                        channel.displayDistance,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Channel name
                Text(
                  channel.name,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                // Description
                Text(
                  channel.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                // Members + Join button
                Row(
                  children: [
                    _MemberAvatars(seeds: channel.memberAvatarSeeds),
                    if (channel.memberCount > 3)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          '+${channel.memberCount - 3}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (channel.memberCount <= 1) ...[
                      const Icon(Icons.person_outline,
                          color: AppTheme.textSecondary, size: 15),
                      const SizedBox(width: 4),
                      const Text(
                        '1 user online',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                    const Spacer(),
                    _JoinButton(
                      isActive: isActive,
                      onTap: onJoin,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _categoryIcon {
    switch (channel.status) {
      case ChannelStatus.activeNow:
        return '🏋️';
      case ChannelStatus.quiet:
        return '📚';
      case ChannelStatus.hotTopic:
        return '☕';
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;

  const _StatusBadge(
      {required this.emoji, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberAvatars extends StatelessWidget {
  final List<String> seeds;
  const _MemberAvatars({required this.seeds});

  @override
  Widget build(BuildContext context) {
    final displayed = seeds.take(3).toList();
    return Row(
      children: List.generate(displayed.length, (i) {
        return Transform.translate(
          offset: Offset(-i * 8.0, 0),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _seedColor(displayed[i]),
              border: Border.all(color: AppTheme.surfaceCard, width: 2),
            ),
            child: Center(
              child: Text(
                displayed[i][0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Color _seedColor(String seed) {
    final colors = [
      const Color(0xFF6B4EAA),
      const Color(0xFF1A6B8A),
      const Color(0xFF8A3B6B),
      const Color(0xFF3B6B8A),
      const Color(0xFF6B8A3B),
    ];
    return colors[seed.hashCode.abs() % colors.length];
  }
}

class _JoinButton extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _JoinButton({required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (isActive) {
      return ElevatedButton.icon(
        onPressed: onTap,
        icon: const Text('→',
            style: TextStyle(fontSize: 16, color: Colors.white)),
        label: const Text('Join'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.electricBlue,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
      );
    }
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.electricBlue,
        side: const BorderSide(color: AppTheme.electricBlue),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: const Text('Join',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}
