import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiraya_central/app/app.dart';
import 'package:kiraya_central/features/splash/presentation/screens/splash_screen.dart';
import 'package:kiraya_central/features/onboarding/presentation/screens/verified_homes_screen.dart';

void main() {
  testWidgets('app starts on splash screen and transitions to verified homes screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KirayaCentralApp()));
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(VerifiedHomesScreen), findsOneWidget);
  });
}
