import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_pong_2p/main.dart';

void main() {
  testWidgets('app boots without crashing', (tester) async {
    await tester.pumpWidget(const GamePong2pApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
    // Tear down cleanly so the splash Timer is cancelled before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
