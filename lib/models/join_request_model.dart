class JoinRequest {
  final String id;
  final String userId;
  final String username;
  final String channelName;
  final String avatarSeed;

  const JoinRequest({
    required this.id,
    required this.userId,
    required this.username,
    required this.channelName,
    required this.avatarSeed,
  });
}
