import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiraya_central/app/app.dart';

void main() {
  testWidgets('app starts on the splash screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KirayaCentralApp()));
    await tester.pumpAndSettle();
    expect(find.text('Splash Screen'), findsOneWidget);
  });
}