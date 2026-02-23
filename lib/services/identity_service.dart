import 'dart:math';

class IdentityService {
  static final IdentityService _instance = IdentityService._internal();
  factory IdentityService() => _instance;
  IdentityService._internal();

  String? _username;

  static const List<String> _adjectives = [
    'NEON', 'GHOST', 'CYBER', 'PIXEL', 'SWIFT', 'DARK',
    'VAPOR', 'ECHO', 'FLUX', 'NOVA', 'PULSE', 'ROGUE',
    'SOLAR', 'STORM', 'TURBO', 'ULTRA', 'VIPER', 'WILD',
    'ALPHA', 'BRAVE', 'CHAOS', 'DELTA', 'IRON', 'JADE',
    'LASER', 'LUCKY', 'MAGIC', 'MYTH', 'NIGHT', 'ORBIT',
  ];

  static const List<String> _nouns = [
    'RIDER', 'WOLF', 'HAWK', 'FOX', 'LYNX', 'RAVEN',
    'SHARK', 'TIGER', 'BLADE', 'COMET', 'DRONE', 'EMBER',
    'FLAME', 'FROST', 'GLITCH', 'HUNTER', 'KRAKEN', 'LANCE',
    'PHANTOM', 'QUASAR', 'SPRITE', 'TITAN', 'VORTEX', 'WRAITH',
    'ZERO', 'APEX', 'BOLT', 'CIRCUIT', 'DAGGER', 'ECHO',
  ];

  String get username {
    _username ??= _generateUsername();
    return _username!;
  }

  void refreshUsername() {
    _username = _generateUsername();
  }

  String _generateUsername() {
    final rng = Random();
    final adj = _adjectives[rng.nextInt(_adjectives.length)];
    final noun = _nouns[rng.nextInt(_nouns.length)];
    final num = rng.nextInt(90) + 10;
    return '${adj}_${noun}_$num';
  }
}
