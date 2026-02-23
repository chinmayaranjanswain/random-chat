import 'dart:async';

class ChatTimerService {
  static const Duration sessionDuration = Duration(minutes: 15);

  final StreamController<Duration> _controller = StreamController<Duration>.broadcast();
  Timer? _timer;
  Duration _remaining = sessionDuration;
  bool _isRunning = false;

  Stream<Duration> get stream => _controller.stream;
  Duration get remaining => _remaining;
  bool get isRunning => _isRunning;

  /// Callback triggered when timer reaches zero
  VoidCallback? onExpired;

  void start() {
    if (_isRunning) return;
    _remaining = sessionDuration;
    _isRunning = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining.inSeconds <= 0) {
        _isRunning = false;
        _timer?.cancel();
        _controller.add(Duration.zero);
        onExpired?.call();
        return;
      }
      _remaining -= const Duration(seconds: 1);
      _controller.add(_remaining);
    });
  }

  void stop() {
    _isRunning = false;
    _timer?.cancel();
  }

  void reset() {
    stop();
    _remaining = sessionDuration;
    _controller.add(_remaining);
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }

  String get formattedRemaining {
    final m = _remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

typedef VoidCallback = void Function();
