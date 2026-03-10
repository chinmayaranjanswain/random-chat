import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:random_chat/providers/app_provider.dart';
import 'package:random_chat/theme/app_theme.dart';
import 'package:random_chat/widgets/message_bubble.dart';
import 'package:random_chat/widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _showTyping = false;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    // Simulate typing indicator periodically
    Future.delayed(const Duration(seconds: 3), _showTypingTemp);
  }

  void _showTypingTemp() {
    if (!mounted) return;
    setState(() => _showTyping = true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showTyping = false);
      Future.delayed(const Duration(seconds: 12), () {
        if (mounted) _showTypingTemp();
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(AppProvider provider) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    provider.sendMessage(text);
    _controller.clear();
    _scrollToBottom();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final messages = provider.messages;
    final channel = provider.activeChannel;

    // If session ended, pop back
    if (provider.state == AppState.lobby && Navigator.of(context).canPop()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }

    // Only auto-scroll when new messages arrive
    if (messages.length != _lastMessageCount) {
      _lastMessageCount = messages.length;
      _scrollToBottom();
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── TOP BAR ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              decoration: BoxDecoration(
                color: AppTheme.background,
                border: Border(
                  bottom: BorderSide(
                      color: AppTheme.divider.withOpacity(0.5), width: 1),
                ),
              ),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () {
                      provider.leaveChannel();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.surfaceCard,
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: AppTheme.textPrimary, size: 18),
                    ),
                  ),
                  // Timer (center)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          provider.formattedTimer,
                          style: GoogleFonts.rajdhani(
                            fontSize: 38,
                            fontWeight: FontWeight.w700,
                            color: _timerColor(provider.remaining),
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'REMAINING',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 3,
                            color: AppTheme.textSecondary.withOpacity(0.7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Menu button
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surfaceCard,
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: const Icon(Icons.more_horiz,
                        color: AppTheme.textPrimary, size: 18),
                  ),
                ],
              ),
            ),

            // ── MESSAGE LIST ─────────────────────────────────────────────
            Expanded(
              child: Stack(
                children: [
                  // Purple glow background
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.neonPurple.withOpacity(0.04),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonPurple.withOpacity(0.06),
                            blurRadius: 80,
                            spreadRadius: 40,
                          ),
                        ],
                      ),
                    ),
                  ),
                  ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 16, bottom: 16),
                    children: [
                      // Encryption pill
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceCard,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: AppTheme.divider, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.neonGreen,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.neonGreen,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Proximity Encryption Active',
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Messages
                      ...messages.map((m) => MessageBubble(message: m)),
                      // Typing indicator
                      if (_showTyping)
                        const Padding(
                          padding: EdgeInsets.only(left: 16, top: 8),
                          child: Row(
                            children: [TypingIndicator()],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // ── INPUT BAR ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: AppTheme.background,
                border: Border(
                  top: BorderSide(
                      color: AppTheme.divider.withOpacity(0.5), width: 1),
                ),
              ),
              child: Row(
                children: [
                  // Attachment button
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surfaceCard,
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: const Icon(Icons.add,
                        color: AppTheme.textSecondary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  // Text field
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(30),
                        border:
                            Border.all(color: AppTheme.divider, width: 1),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 15),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(provider),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                              color: AppTheme.textHint, fontSize: 14),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Send button
                  GestureDetector(
                    onTap: () => _sendMessage(provider),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            AppTheme.neonPurple,
                            Color(0xFF6D28D9),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonPurple.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.send,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _timerColor(Duration remaining) {
    if (remaining.inMinutes < 2) return const Color(0xFFE74C3C);
    if (remaining.inMinutes < 5) return AppTheme.activeNow;
    return AppTheme.textPrimary;
  }
}
