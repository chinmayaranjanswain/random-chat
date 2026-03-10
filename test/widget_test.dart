import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:random_chat/main.dart';
import 'package:random_chat/providers/app_provider.dart';

void main() {
  group('RadarScreen smoke test', () {
    testWidgets('App launches and RadarScreen renders without crashing',
        (WidgetTester tester) async {
      // Build the full app
      await tester.pumpWidget(const RandomChatApp());

      // Give animations a frame to settle
      await tester.pump();

      // Radar screen should now be displayed
      expect(find.text('RANDOM'), findsOneWidget);
      expect(find.text('CHAT'), findsOneWidget);
      expect(find.text('SCANNING FOR NEARBY CHANNELS'), findsOneWidget);
    });

    testWidgets('AppProvider initialises without error', (tester) async {
      late AppProvider provider;

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) {
            provider = AppProvider();
            return provider;
          },
          child: const MaterialApp(home: Scaffold()),
        ),
      );

      await tester.pump();

      // Provider should be in scanning state initially
      expect(provider.state, AppState.scanning);
      expect(provider.channels, isEmpty);
      expect(provider.messages, isEmpty);

      provider.dispose();
    });
  });
}
