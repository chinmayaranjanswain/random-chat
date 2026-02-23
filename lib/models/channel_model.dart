import 'dart:math';

enum ChannelStatus { activeNow, quiet, hotTopic }

class Channel {
  final String id;
  final String name;
  final String description;
  final double distanceFt;
  final int memberCount;
  final ChannelStatus status;
  final List<String> memberAvatarSeeds;
  final String hostId;
  final bool isHost;

  const Channel({
    required this.id,
    required this.name,
    required this.description,
    required this.distanceFt,
    required this.memberCount,
    required this.status,
    required this.memberAvatarSeeds,
    required this.hostId,
    this.isHost = false,
  });

  String get displayDistance {
    if (distanceFt < 1) return '< 1ft away';
    return '${distanceFt.round()}ft away';
  }

  String get statusLabel {
    switch (status) {
      case ChannelStatus.activeNow:
        return 'ACTIVE NOW';
      case ChannelStatus.quiet:
        return 'QUIET';
      case ChannelStatus.hotTopic:
        return 'HOT TOPIC';
    }
  }

  String get statusEmoji {
    switch (status) {
      case ChannelStatus.activeNow:
        return '⚡';
      case ChannelStatus.quiet:
        return '🎧';
      case ChannelStatus.hotTopic:
        return '🔥';
    }
  }

  factory Channel.random(String name, String description, ChannelStatus status) {
    final rng = Random();
    return Channel(
      id: 'ch_${rng.nextInt(99999)}',
      name: name,
      description: description,
      distanceFt: (rng.nextInt(200) + 5).toDouble(),
      memberCount: rng.nextInt(10) + 1,
      status: status,
      memberAvatarSeeds: List.generate(3, (_) => rng.nextInt(9999).toString()),
      hostId: 'host_${rng.nextInt(999)}',
    );
  }
}
