import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:random_chat/providers/app_provider.dart';
import 'package:random_chat/screens/lobby_screen.dart';
import 'package:random_chat/theme/app_theme.dart';
import 'package:random_chat/widgets/radar_ring.dart';

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _dotController;
  late Animation<double> _dotAnim;
  AppProvider? _provider; // keep ref so we can always removeListener

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _dotAnim = Tween<double>(begin: 0.3, end: 1.0).animate(_dotController);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider = context.read<AppProvider>();
      _provider!.addListener(_onStateChanged);
    });
  }

  void _onStateChanged() {
    if (_provider?.state == AppState.lobby && mounted) {
      _provider!.removeListener(_onStateChanged);
      _provider = null;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => const LobbyScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  void dispose() {
    _provider?.removeListener(_onStateChanged); // always clean up
    _provider = null;
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final pingCount = provider.pingCount;
    final username = provider.username;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Background gradient glow
          Positioned(
            top: MediaQuery.of(context).size.height * 0.2,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.electricBlue.withOpacity(0.08),
                    blurRadius: 120,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
          // Radar rings
          RadarRing(
            size: 320,
            color: AppTheme.electricBlue,
            delay: Duration.zero,
          ),
          RadarRing(
            size: 240,
            color: AppTheme.electricBlue.withOpacity(0.7),
            delay: const Duration(milliseconds: 800),
          ),
          RadarRing(
            size: 160,
            color: AppTheme.neonPurple.withOpacity(0.6),
            delay: const Duration(milliseconds: 1600),
          ),
          // Center content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App logo / title
              Column(
                children: [
                  ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      colors: [AppTheme.electricBlue, AppTheme.neonPurple],
                    ).createShader(rect),
                    child: Text(
                      'RANDOM',
                      style: GoogleFonts.rajdhani(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 8,
                      ),
                    ),
                  ),
                  Text(
                    'CHAT',
                    style: GoogleFonts.rajdhani(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                      letterSpacing: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              // Ping count badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                      color: AppTheme.electricBlue.withOpacity(0.3), width: 1),
                ),
                child: AnimatedBuilder(
                  animation: _dotAnim,
                  builder: (_, __) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.electricBlue
                              .withOpacity(_dotAnim.value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        pingCount > 0
                            ? '$pingCount BLE pings detected'
                            : 'Scanning for nearby devices...',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Username
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.neonPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppTheme.neonPurple.withOpacity(0.3), width: 1),
                ),
                child: Text(
                  username,
                  style: GoogleFonts.rajdhani(
                    color: AppTheme.neonPurpleLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Scanning label
              Text(
                'SCANNING FOR NEARBY CHANNELS',
                style: TextStyle(
                  color: AppTheme.textSecondary.withOpacity(0.6),
                  fontSize: 11,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
