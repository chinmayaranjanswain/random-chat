import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:random_chat/providers/app_provider.dart';
import 'package:random_chat/screens/radar_screen.dart';
import 'package:random_chat/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RandomChatApp());
}

class RandomChatApp extends StatelessWidget {
  const RandomChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'Random Chat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const RadarScreen(),
      ),
    );
  }
}
