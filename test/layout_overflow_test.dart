import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiraya_central/app/bindings/app_bindings.dart';
import 'package:kiraya_central/app/theme/app_theme.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/listing_submitted_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_location_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_photos_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_price_and_size_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/review_and_publish_screen.dart';
import 'package:kiraya_central/features/authentication/presentation/screens/create_account_screen.dart';
import 'package:kiraya_central/features/authentication/presentation/screens/login_screen.dart';
import 'package:kiraya_central/features/home/presentation/screens/home_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/managed_properties_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/managed_property_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/property_papers_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/report_screen.dart';
import 'package:kiraya_central/features/services/presentation/screens/rent_estimate_screen.dart';
import 'package:kiraya_central/features/profile/presentation/screens/guest_profile_screen.dart';
import 'package:kiraya_central/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/property_details_body.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_details_and_amenities_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_type_and_basics_screen.dart';
import 'package:kiraya_central/features/search/presentation/screens/property_map_screen.dart';
import 'package:kiraya_central/features/search/presentation/screens/search_results_screen.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

import 'support/fake_server.dart';

const testListing = DemoListing(
  id: '1',
  title: 'Test Listing',
  locality: 'Kondapur',
  city: 'Hyderabad',
  priceLabel: '₹30,000/month',
  meta: '3 BHK · 1,500 sq ft',
  image: '',
  badge: 'For rent',
  isSale: false,
  description: 'Test description',
  telephone: '+919876543210',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    FakeServer();
    AppBindings().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpAtSize(
    WidgetTester tester,
    Widget child,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };

    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: child,
        ),
      );
      await tester.pumpAndSettle();
    } finally {
      FlutterError.onError = previousOnError;
    }

    expect(
      errors,
      isEmpty,
      reason: errors.map((e) => e.exceptionAsString()).join('\n'),
    );
  }

  for (final size in [const Size(360, 800), const Size(392.7, 800)]) {
    final label = '${size.width}x${size.height}';

    testWidgets('HomeScreen with bottom nav renders without overflow at $label',
        (tester) async {
      await pumpAtSize(
        tester,
        const Scaffold(
          body: HomeScreen(),
          bottomNavigationBar: AppBottomNavigation(current: AppTab.home),
        ),
        size,
      );

      await tester.scrollUntilVisible(
        find.text('Our services'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Our services'), findsOneWidget);
      expect(find.text('Property management'), findsOneWidget);
      expect(find.text('Rental agreements'), findsOneWidget);
    });

    testWidgets('LoginScreen and CreateAccountScreen render without overflow at $label',
        (tester) async {
      await pumpAtSize(tester, const LoginScreen(), size);
      expect(find.text('Welcome back'), findsOneWidget);

      await pumpAtSize(tester, const CreateAccountScreen(), size);
      expect(find.text('Create account'), findsWidgets);
    });

    testWidgets('PropertyDetailsBody renders without overflow at $label',
        (tester) async {
      await pumpAtSize(
        tester,
        PropertyDetailsBody(listing: testListing),
        size,
      );
      expect(find.text('Call'), findsOneWidget);
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);

      final backTop = tester.getTopLeft(find.byType(IconButton).first).dy;
      expect(backTop, lessThan(60));
    });

    testWidgets('Listing wizard screens render without overflow at $label',
        (tester) async {
      await pumpAtSize(tester, const PropertyTypeAndBasicsScreen(), size);
      expect(find.text('Type & basics'), findsOneWidget);

      await pumpAtSize(
        tester,
        const PropertyDetailsAndAmenitiesScreen(),
        size,
      );
      expect(find.text('Unfurnished'), findsOneWidget);

      for (final screen in const [
        PropertyLocationScreen(),
        PropertyPriceAndSizeScreen(),
        PropertyPhotosScreen(),
        ReviewAndPublishScreen(),
        ListingSubmittedScreen(),
      ]) {
        await pumpAtSize(tester, screen, size);
      }
    });

    testWidgets('Profile and search screens render without overflow at $label',
        (tester) async {
      await tester.runAsync(
        () => Get.find<AuthController>().loginWithEmail(
          emailInput: 'asha@example.test',
          passwordInput: 'pw',
        ),
      );
      await pumpAtSize(tester, const UserProfileScreen(), size);
      expect(find.text('My listings'), findsOneWidget);

      await pumpAtSize(tester, const ManagedPropertiesScreen(), size);
      expect(find.text('2 photos/videos, 1 report'), findsOneWidget);
      await pumpAtSize(tester, const ManagedPropertyScreen(id: '9'), size);
      expect(find.text('Statement · October 2026'), findsOneWidget);
      await pumpAtSize(tester, const ReportScreen(id: '4'), size);
      expect(find.text('Still to be paid to you'), findsOneWidget);
      expect(find.text('₹7,000'), findsOneWidget);
      await pumpAtSize(tester, const PropertyPapersScreen(type: 'rent', id: '1'), size);
      expect(find.text('No documents yet.'), findsOneWidget);
      await pumpAtSize(tester, const RentEstimateScreen(), size);

      await pumpAtSize(tester, const GuestProfileScreen(), size);
      expect(find.text('Not signed in'), findsOneWidget);

      await pumpAtSize(tester, const SearchResultsScreen(), size);
      expect(find.text('12 homes'), findsOneWidget);

      await pumpAtSize(tester, const PropertyMapScreen(), size);
      // None of them has a location, so none is put on the map.
      expect(find.text('0 of 12 homes'), findsOneWidget);
    });
  }
}
