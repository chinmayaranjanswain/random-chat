import 'package:flutter/material.dart';
import 'package:random_chat/theme/app_theme.dart';

class RadarRing extends StatefulWidget {
  final double size;
  final Color color;
  final Duration delay;

  const RadarRing({
    super.key,
    required this.size,
    required this.color,
    this.delay = Duration.zero,
  });

  @override
  State<RadarRing> createState() => _RadarRingState();
}

class _RadarRingState extends State<RadarRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _opacityAnim = Tween<double>(begin: 0.8, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    Future.delayed(widget.delay, () {
      if (mounted) _controller.repeat();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Container(
        width: widget.size * _scaleAnim.value,
        height: widget.size * _scaleAnim.value,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.color.withOpacity(_opacityAnim.value),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
