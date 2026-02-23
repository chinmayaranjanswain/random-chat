import 'dart:async';
import 'dart:math';
import 'package:random_chat/models/channel_model.dart';
import 'package:random_chat/models/message_model.dart';
import 'package:random_chat/models/join_request_model.dart';
import 'package:random_chat/services/identity_service.dart';

/// Mock BLE service that simulates scanning, join requests, and messaging
/// for emulator/testing. Swap with a real BleService on physical devices.
class MockBleService {
  static final MockBleService _instance = MockBleService._internal();
  factory MockBleService() => _instance;
  MockBleService._internal();

  final _rng = Random();
  final _identity = IdentityService();

  // Stream controllers
  final _channelStreamController = StreamController<List<Channel>>.broadcast();
  final _joinRequestController = StreamController<List<JoinRequest>>.broadcast();
  final _messageController = StreamController<Message>.broadcast();
  final _pingCountController = StreamController<int>.broadcast();

  Stream<List<Channel>> get channelStream => _channelStreamController.stream;
  Stream<List<JoinRequest>> get joinRequestStream => _joinRequestController.stream;
  Stream<Message> get messageStream => _messageController.stream;
  Stream<int> get pingCountStream => _pingCountController.stream;

  bool _isScanning = false;
  int _pingCount = 0;
  Timer? _scanTimer;
  Timer? _msgTimer;

  static const List<Map<String, dynamic>> _mockChannels = [
    {
      'name': '#TreadmillComplainers',
      'desc': 'Venting about incline levels and broken equipment...',
      'status': ChannelStatus.activeNow,
      'dist': 15.0,
      'members': 6,
    },
    {
      'name': '#LibraryGhost',
      'desc': 'Shhh. Discussing the mystery novel in aisle 4.',
      'status': ChannelStatus.quiet,
      'dist': 40.0,
      'members': 1,
    },
    {
      'name': '#CoffeeShopVibes',
      'desc': 'Is the wifi down for everyone or just me?',
      'status': ChannelStatus.hotTopic,
      'dist': 100.0,
      'members': 8,
    },
  ];

  static const List<Map<String, String>> _mockRequesters = [
    {'name': 'Anonymous Fox', 'channel': '#CoffeeShopVibes', 'seed': 'fox'},
    {'name': 'Blue Walker', 'channel': '#LibraryGhost', 'seed': 'blue'},
  ];

  void startScanning() {
    if (_isScanning) return;
    _isScanning = true;
    _pingCount = 0;

    // Simulate BLE pings coming in
    _scanTimer = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (!_isScanning) {
        t.cancel();
        return;
      }
      _pingCount = (_pingCount + _rng.nextInt(2)).clamp(0, 12);
      _pingCountController.add(_pingCount);
    });

    // After 3 seconds, emit channels + join requests (simulating discovery)
    Timer(const Duration(seconds: 3), () {
      if (!_isScanning) return;
      final channels = _mockChannels.map((c) => Channel(
        id: 'ch_${c['name']}',
        name: c['name'] as String,
        description: c['desc'] as String,
        distanceFt: c['dist'] as double,
        memberCount: c['members'] as int,
        status: c['status'] as ChannelStatus,
        memberAvatarSeeds: List.generate(3, (i) => '${c['name']}_$i'),
        hostId: 'mock_host',
      )).toList();

      _channelStreamController.add(channels);

      final requests = _mockRequesters.map((r) => JoinRequest(
        id: 'req_${r['name']}',
        userId: 'user_${r['seed']}',
        username: r['name']!,
        channelName: r['channel']!,
        avatarSeed: r['seed']!,
      )).toList();
      _joinRequestController.add(requests);
    });
  }

  void stopScanning() {
    _isScanning = false;
    _scanTimer?.cancel();
  }

  bool get isScanning => _isScanning;

  /// Simulates a connected session - starts firing mock messages
  void startMockChatSession(String channelName) {
    final mockMessages = [
      'Are you in range?',
      'Yes. 15 minutes before the key expires.',
      'Did anyone find the study group?',
      'Still waiting on the signal...',
      'Meet near the entrance.',
    ];
    int idx = 0;

    _msgTimer = Timer.periodic(const Duration(seconds: 8), (t) {
      if (idx >= mockMessages.length) { t.cancel(); return; }
      _messageController.add(Message(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        content: mockMessages[idx++],
        senderId: 'remote_user',
        senderName: 'ANONYMOUS',
        timestamp: DateTime.now(),
        isMe: false,
      ));
    });
  }

  void sendMessage(String content, String channelId) {
    // In a real BLE impl this would write to the GATT characteristic
    // For mock, message is already added by the provider directly
  }

  void stopChatSession() {
    _msgTimer?.cancel();
  }

  void dispose() {
    stopScanning();
    stopChatSession();
    _channelStreamController.close();
    _joinRequestController.close();
    _messageController.close();
    _pingCountController.close();
  }
}
