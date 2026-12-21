import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiraya_central/app/app.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/app/config/development_config.dart';
import 'package:kiraya_central/app/config/environment.dart';
import 'package:kiraya_central/app/config/production_config.dart';
import 'package:kiraya_central/app/bindings/app_bindings.dart';
import 'package:kiraya_central/app/router/app_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/shell/bottom_navigation_controller.dart';
import 'package:kiraya_central/app/theme/app_theme.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/features/favorites/presentation/screens/saved_properties_screen.dart';
import 'package:kiraya_central/features/home/presentation/controllers/home_controller.dart';
import 'package:kiraya_central/features/home/presentation/screens/home_screen.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/profile/presentation/screens/guest_profile_screen.dart';
import 'package:kiraya_central/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/nearby_places.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/property_details_body.dart';
import 'package:kiraya_central/features/property_listing/data/repositories/property_listing_repository_impl.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/listing_submitted_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_location_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_photos_screen.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/search/presentation/screens/search_results_screen.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
import 'package:kiraya_central/features/services/presentation/screens/rent_estimate_screen.dart';
import 'package:kiraya_central/features/splash/presentation/controllers/splash_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

import 'support/fake_server.dart';

/// Signs in and lets what that loads (saved homes, profile) arrive.
Future<void> signIn() async {
  await Get.find<AuthController>().loginWithEmail(
    emailInput: 'asha@example.test',
    passwordInput: 'pw',
  );
  await Future<void>.delayed(const Duration(milliseconds: 50));
}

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

late FakeServer server;

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    Get.reset();
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeServer();
    AppBindings().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  test('AppBindings registers all feature GetX controllers', () {
    expect(Get.isRegistered<BottomNavigationController>(), isTrue);
    expect(Get.isRegistered<AuthController>(), isTrue);
    expect(Get.isRegistered<FavoritesController>(), isTrue);
    expect(Get.isRegistered<ProfileController>(), isTrue);
    expect(Get.find<SplashController>(), isNotNull);
    expect(Get.find<HomeController>(), isNotNull);
    expect(Get.find<PropertySearchController>(), isNotNull);
    expect(Get.find<PropertyDetailsController>(), isNotNull);
    expect(Get.find<PropertyListingController>(), isNotNull);
    expect(Get.find<ServicesController>(), isNotNull);
  });






  testWidgets('PropertyDetailsController triggers call, whatsapp, and share actions',
      (tester) async {
    final details = Get.find<PropertyDetailsController>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        details.makePhoneCall('+91 98765 43210', context),
                    child: const Text('Test Call'),
                  ),
                  ElevatedButton(
                    onPressed: () => details.openWhatsApp(
                      '+91 98765 43210',
                      '3 BHK Apartment',
                      context,
                    ),
                    child: const Text('Test WhatsApp'),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        details.shareProperty(testListing, context),
                    child: const Text('Test Share'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Test Call'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test WhatsApp'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test Share'));
    await tester.pumpAndSettle();
  });

  testWidgets('HomeScreen reacts to Rent/Buy toggle via HomeController',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹30,000/month'), findsWidgets);

    await tester.tap(find.text('Buy'));
    await tester.pumpAndSettle();

    expect(find.text('₹1.45 Cr'), findsWidgets);
  });

  testWidgets('SavedPropertiesScreen updates reactively via FavoritesController',
      (tester) async {
    final favorites = Get.find<FavoritesController>();
    await tester.runAsync(signIn);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SavedPropertiesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 listings saved'), findsOneWidget);

    await tester.runAsync(() => favorites.toggleSaved(favorites.savedListings.first));
    await tester.pumpAndSettle();

    expect(find.text('1 listing saved'), findsOneWidget);

    await tester.runAsync(() => favorites.toggleSaved(favorites.savedListings.first));
    await tester.pumpAndSettle();

    expect(find.text('No saved listings'), findsOneWidget);
    expect(find.text('Browse listings'), findsOneWidget);
  });


  testWidgets('Help & contact sends the message to the team', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const GuestProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & contact'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Asha');
    await tester.enterText(find.byType(TextField).at(1), 'not-an-email');
    await tester.enterText(find.byType(TextField).at(2), 'Hello');
    await tester.tap(find.text('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'asha@example.test');
    await tester.tap(find.text('Send message'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(
      server.to('POST /api/mobile/v1/contact').single.data,
      {'name': 'Asha', 'email': 'asha@example.test', 'message': 'Hello'},
    );
  });

  testWidgets('Rent estimate checks the form, then shows the rent', (tester) async {
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.answers['POST /api/mobile/v1/market-analysis/estimate'] =
        (200, {'roundedPred': 32000, 'reasoning': 'Close to offices.'});
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const RentEstimateScreen()),
    );
    await tester.pumpAndSettle();
    Future<void> choose(int dropdown, String option) async {
      await tester.tap(find.byType(DropdownButton<String>).at(dropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await choose(0, 'Hyderabad');
    await tester.tap(find.text('Estimate the rent'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an area from the list'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Kondapur');
    await tester.enterText(find.byType(TextField).last, '1,200');
    await choose(1, '2');
    await choose(2, 'Furnished');
    await tester.tap(find.text('Estimate the rent'));
    await tester.pumpAndSettle();
    expect(find.text('₹32,000/month'), findsOneWidget);
    expect(
      server.to('POST /api/mobile/v1/market-analysis/estimate').single.data,
      {'city': 'Hyderabad', 'area': 'Kondapur', 'size': 1200, 'bhk': 2, 'furnishing': 'Furnished'},
    );
  });

  testWidgets('A home on the map lists what is nearby', (tester) async {
    server.answers['GET /api/mobile/v1/listings/rent/1/nearby'] = (200, {
      'items': [
        {'name': 'Public School', 'category': 'School', 'metres': 454},
        {'name': 'Kondapur Station', 'category': 'Transport', 'metres': 1260},
      ],
    });
    final listing = DemoListing.fromJson(
      FakeServer.listing(1, extra: {'latitude': 17.4, 'longitude': 78.3}),
    );
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: Scaffold(body: NearbyPlaces(listing: listing))),
    );
    await tester.pumpAndSettle();
    expect(find.text('450 m'), findsOneWidget);
    expect(find.text('1.3 km'), findsOneWidget);
  });

  testWidgets('An unpaid listing never reads as live, even once signed out', (tester) async {
    final listing = Get.find<PropertyListingController>();
    listing.created.value = const CreatedListing(
      id: '2',
      type: 'rent',
      requiresPayment: true,
      skippedFiles: [],
    );
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ListingSubmittedScreen()),
    );
    await tester.pumpAndSettle();
    listing.resetDraft();
    await tester.pumpAndSettle();
    expect(find.text('One step left'), findsOneWidget);
    expect(find.text('Your listing is live'), findsNothing);
  });

  testWidgets('Back does nothing while a listing is being sent', (tester) async {
    final listing = Get.find<PropertyListingController>();
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const Text('before')));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const PropertyPhotosScreen()));
    await tester.pumpAndSettle();

    listing.isSubmitting.value = true;
    await tester.pump();
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.byType(PropertyPhotosScreen), findsOneWidget);

    listing.isSubmitting.value = false;
    await tester.pump();
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('before'), findsOneWidget);
  });

  testWidgets('PropertyLocationScreen says what is missing',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const PropertyLocationScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the address'), findsOneWidget);
  });

  testWidgets('PropertyDetailsBody opens Schedule a visit sheet and sends the request',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PropertyDetailsBody(listing: testListing),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Schedule a visit'), findsOneWidget);
    expect(find.text('Select date and time'), findsOneWidget);

    await tester.tap(find.byType(ChoiceChip).first);
    await tester.tap(find.text('Morning · 9am–12pm'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Request visit'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Asha Rao');
    await tester.enterText(find.byType(TextField).last, '9876543210');
    await tester.tap(find.text('Request visit'));
    await tester.pumpAndSettle();
    // Let the confirmation banner finish.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(
      server.to('POST /api/mobile/v1/listings/rent/1/visits'),
      hasLength(1),
    );

    expect(find.text('Requested'), findsOneWidget);
  });

  testWidgets('AppBottomNavigation updates BottomNavigationController tab',
      (tester) async {
    final nav = Get.find<BottomNavigationController>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigation(
            current: AppTab.home,
            onSelected: nav.setTab,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(nav.currentTab.value, AppTab.saved);
    expect(nav.currentIndex.value, 2);
  });


  testWidgets('SearchResultsScreen opens Filters sheet and shows empty results state',
      (tester) async {
    final search = Get.find<PropertySearchController>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SearchResultsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12 homes'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Listing type'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    server.answers['GET /api/mobile/v1/properties'] =
        (200, {'items': <Object>[], 'total': 0, 'relaxed': <String>[], 'nearFound': true});
    search.retry();
    await tester.pumpAndSettle();
    expect(find.text('No results found'), findsOneWidget);

    server.answers.clear();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('12 homes'), findsOneWidget);
  });

  testWidgets('UserProfileScreen opens Log out confirmation dialog',
      (tester) async {
    await tester.runAsync(signIn);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const UserProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Log out?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsNothing);
  });

  testWidgets('GoRouter navigates across bottom tabs cleanly', (tester) async {
    await tester.runAsync(signIn);
    appRouter.go(RoutePaths.home);
    await tester.pumpWidget(const KirayaCentralApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('2 listings saved'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My listings'), findsOneWidget);
  });

  test('AppConfig resolves debug and production URLs according to environment', () {
    final devConfig = DevelopmentConfig.config;
    expect(devConfig.environment, AppEnvironment.development);
    expect(devConfig.baseUrl, AppConfig.defaultDebugBaseUrl);
    expect(devConfig.registerUrl, contains('/api/register'));

    final prodConfig = ProductionConfig.config;
    expect(prodConfig.environment, AppEnvironment.production);
    expect(prodConfig.baseUrl, 'https://www.kirayacentral.com');
    expect(prodConfig.registerUrl, 'https://www.kirayacentral.com/api/register');
  });

  test('AuthController triggers sendForgotPassword API endpoint', () async {
    final auth = Get.find<AuthController>();
    expect(await auth.sendForgotPassword('test@example.com'), isTrue);
    server.answers['POST /api/mobile/v1/auth/forgot-password'] =
        (502, {'error': 'We could not send the email.'});
    expect(await auth.sendForgotPassword('test@example.com'), isFalse);
    expect(auth.errorMessage.value, 'We could not send the email.');
  });
}
