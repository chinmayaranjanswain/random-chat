import 'dart:async';
import 'package:flutter/material.dart';
import 'package:random_chat/models/channel_model.dart';
import 'package:random_chat/models/join_request_model.dart';
import 'package:random_chat/models/message_model.dart';
import 'package:random_chat/services/ble_service.dart';
import 'package:random_chat/services/chat_timer_service.dart';
import 'package:random_chat/services/identity_service.dart';

enum AppState { scanning, lobby, chat }

class AppProvider extends ChangeNotifier {
  final _ble = MockBleService();
  final _identity = IdentityService();
  final _timer = ChatTimerService();

  AppState _state = AppState.scanning;
  List<Channel> _channels = [];
  List<JoinRequest> _joinRequests = [];
  List<Message> _messages = [];
  Channel? _activeChannel;
  int _pingCount = 0;
  Duration _remaining = ChatTimerService.sessionDuration;
  int _navIndex = 0;

  StreamSubscription? _channelSub;
  StreamSubscription? _requestSub;
  StreamSubscription? _messageSub;
  StreamSubscription? _pingSub;
  StreamSubscription? _timerSub;

  AppState get state => _state;
  List<Channel> get channels => _channels;
  List<JoinRequest> get joinRequests => _joinRequests;
  List<Message> get messages => _messages;
  Channel? get activeChannel => _activeChannel;
  int get pingCount => _pingCount;
  Duration get remaining => _remaining;
  String get username => _identity.username;
  int get navIndex => _navIndex;

  AppProvider() {
    _init();
  }

  void _init() {
    _pingSub = _ble.pingCountStream.listen((count) {
      _pingCount = count;
      notifyListeners();
    });

    _channelSub = _ble.channelStream.listen((channels) {
      _channels = channels;
      if (_state == AppState.scanning) {
        _state = AppState.lobby;
      }
      notifyListeners();
    });

    _requestSub = _ble.joinRequestStream.listen((reqs) {
      _joinRequests = reqs;
      notifyListeners();
    });

    _messageSub = _ble.messageStream.listen((msg) {
      _messages = [..._messages, msg];
      notifyListeners();
    });

    _timerSub = _timer.stream.listen((remaining) {
      _remaining = remaining;
      if (remaining == Duration.zero) {
        _endSession();
      }
      notifyListeners();
    });

    _timer.onExpired = _endSession;

    _ble.startScanning();
  }

  void setNavIndex(int index) {
    _navIndex = index;
    notifyListeners();
  }

  void joinChannel(Channel channel) {
    _activeChannel = channel;
    _messages = [];
    _state = AppState.chat;
    _timer.start();
    _ble.startMockChatSession(channel.name);
    notifyListeners();
  }

  void sendMessage(String content) {
    if (_activeChannel == null || content.trim().isEmpty) return;
    final msg = Message(
      id: 'my_${DateTime.now().millisecondsSinceEpoch}',
      content: content.trim(),
      senderId: _identity.username,
      senderName: 'YOU',
      timestamp: DateTime.now(),
      isMe: true,
    );
    _messages = [..._messages, msg];
    _ble.sendMessage(content, _activeChannel!.id);
    notifyListeners();
  }

  void acceptJoinRequest(JoinRequest req) {
    _joinRequests = _joinRequests.where((r) => r.id != req.id).toList();
    notifyListeners();
  }

  void denyJoinRequest(JoinRequest req) {
    _joinRequests = _joinRequests.where((r) => r.id != req.id).toList();
    notifyListeners();
  }

  void createChannel(String name, String description) {
    final newChannel = Channel(
      id: 'ch_my_${DateTime.now().millisecondsSinceEpoch}',
      name: '#$name',
      description: description,
      distanceFt: 0,
      memberCount: 1,
      status: ChannelStatus.activeNow,
      memberAvatarSeeds: [_identity.username],
      hostId: _identity.username,
      isHost: true,
    );
    _channels = [newChannel, ..._channels];
    joinChannel(newChannel);
  }

  void _endSession() {
    _ble.stopChatSession();
    _timer.stop();
    _messages = [];
    _activeChannel = null;
    _state = AppState.lobby;
    notifyListeners();
  }

  void leaveChannel() {
    _endSession();
  }

  String get formattedTimer {
    final m = _remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _channelSub?.cancel();
    _requestSub?.cancel();
    _messageSub?.cancel();
    _pingSub?.cancel();
    _timerSub?.cancel();
    _timer.dispose();
    _ble.dispose();
    super.dispose();
  }
}
