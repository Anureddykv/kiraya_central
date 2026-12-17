import 'package:material_ui/material_ui.dart';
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
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/core/storage/secure_storage_service.dart';
import 'package:kiraya_central/features/authentication/presentation/screens/phone_verification_screen.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/features/favorites/presentation/screens/saved_properties_screen.dart';
import 'package:kiraya_central/features/home/presentation/controllers/home_controller.dart';
import 'package:kiraya_central/features/home/presentation/screens/home_screen.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/profile/presentation/screens/guest_profile_screen.dart';
import 'package:kiraya_central/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/property_details_body.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_location_screen.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/search/presentation/screens/search_results_screen.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
import 'package:kiraya_central/features/splash/presentation/controllers/splash_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

const testListing = DemoListing(
  id: '1',
  title: 'Test Listing',
  locality: 'Kondapur',
  city: 'Hyderabad',
  priceLabel: '₹30,000/month',
  meta: '3 BHK · 1,500 sq ft',
  image: 'https://www.kirayacentral.com/images/listing/test.jpg',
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
    Get.reset();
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

  test('AuthController handles phone masking, OTP validation, and logout', () async {
    final auth = AuthController(sessionStorage: _MemorySessionStorage());
    auth.setPhoneNumber('91234 56789');
    expect(auth.maskedPhone, '+91 ·· ····· 6789');

    expect(auth.isOtpReady, isFalse);
    expect(await auth.verifyOtp(), isFalse);
    expect(auth.errorMessage.value, isNotNull);

    auth.setRole(UserRole.owner);
    auth.setFullName('Ananya');
    auth.setOtpCode('999999');
    expect(await auth.verifyOtp(), isFalse);
    expect(auth.errorMessage.value, 'Incorrect code. Try again.');

    auth.setOtpCode('123456');
    expect(auth.isOtpReady, isTrue);
    auth.resendSeconds.value = 0;
    auth.resendOtp();
    expect(auth.otpCode.value, '');
    expect(auth.isOtpReady, isFalse);

    auth.setOtpCode('123456');
    expect(auth.isOtpReady, isTrue);
    expect(await auth.verifyOtp(), isTrue);
    expect(auth.isLoggedIn.value, isTrue);
    expect(auth.currentUser.value?.name, 'Ananya');
    expect(auth.currentUser.value?.role, UserRole.owner);

    await auth.logout();
    expect(auth.isLoggedIn.value, isFalse);
    expect(auth.currentUser.value, isNull);
  });

  test('HomeController filters listings by rent/buy mode and category', () {
    final home = Get.find<HomeController>();
    expect(home.isRent.value, isTrue);
    expect(home.filteredListings.every((l) => !l.isSale), isTrue);

    home.setRentMode(false);
    expect(home.filteredListings.every((l) => l.isSale), isTrue);
    expect(home.filteredListings.length, 1);

    home.setRentMode(true);
    home.selectCategory('Apartment');
    expect(
      home.filteredListings.every(
        (l) => l.title.toLowerCase().contains('apartment'),
      ),
      isTrue,
    );
  });

  test('PropertySearchController filters, sorts, and manages recent searches', () {
    final search = Get.find<PropertySearchController>();
    expect(search.results.length, 10);

    search.selectLocality('Kondapur');
    expect(search.results.length, 1);
    expect(search.results.first.locality, 'Kondapur');

    search.clearLocalityFilter();
    search.cycleSortOption();
    expect(search.sortBy.value, SearchSortOption.priceLowToHigh);

    search.applySearch('Hitech City');
    expect(search.recentSearches.first, 'Hitech City');

    search.clearRecentSearches();
    expect(search.recentSearches, isEmpty);
  });

  test('PropertyListingController updates draft and publishes to ProfileController', () {
    final listing = Get.find<PropertyListingController>();
    final profile = Get.find<ProfileController>();
    final initialCount = profile.myListings.length;

    listing.setListingType('For sale');
    listing.setPropertyType('Villa');
    listing.setBhk('4');
    listing.setLocality('Jubilee Hills');
    listing.setMonthlyRent('25000000');
    listing.toggleAmenity('Gym');
    listing.addSamplePhoto();

    expect(listing.draft.value.photos.length, 1);
    expect(listing.draft.value.amenities.contains('Gym'), isTrue);

    listing.publishListing();
    expect(profile.myListings.length, initialCount + 1);
    expect(profile.myListings.first.title, '4 BHK, Jubilee Hills');
    expect(profile.myListings.first.status, 'Under review');
  });

  test('PropertyDetailsController schedules visit into ProfileController', () {
    final details = Get.find<PropertyDetailsController>();
    final profile = Get.find<ProfileController>();
    final initialVisits = profile.visitRequests.length;

    details.scheduleVisit(testListing);
    expect(details.isVisitScheduled(testListing.id), isTrue);
    expect(profile.visitRequests.length, initialVisits + 1);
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

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SavedPropertiesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 listings saved'), findsOneWidget);

    favorites.toggleSaved('1');
    await tester.pumpAndSettle();

    expect(find.text('2 listings saved'), findsOneWidget);

    favorites.toggleSaved('2');
    favorites.toggleSaved('3');
    await tester.pumpAndSettle();

    expect(find.text('No saved listings'), findsOneWidget);
    expect(find.text('Browse listings'), findsOneWidget);
  });

  testWidgets('PhoneVerificationScreen enables Verify button on 6-digit OTP',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const PhoneVerificationScreen(),
      ),
    );
    await tester.pump();

    final auth = Get.find<AuthController>();
    expect(auth.isOtpReady, isFalse);

    final fields = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(fields.at(i), '${i + 1}');
    }
    await tester.pump();

    expect(auth.otpCode.value, '123456');
    expect(auth.isOtpReady, isTrue);
  });

  testWidgets('GuestProfileScreen toggles platform and notifications via ProfileController',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const GuestProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final profile = Get.find<ProfileController>();
    expect(profile.prototypePlatform.value, 'android');

    await tester.tap(find.text('IOS'));
    await tester.pumpAndSettle();
    expect(profile.prototypePlatform.value, 'ios');

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(profile.notificationsEnabled.value, isFalse);
  });

  testWidgets('PropertyLocationScreen shows validation error when locality is empty',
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

    expect(find.text('Locality is required to continue'), findsOneWidget);
  });

  testWidgets('PropertyDetailsBody opens Schedule a visit sheet and confirms visit',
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

    await tester.tap(find.text('Mon 9'));
    await tester.tap(find.text('11:00 AM'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm visit'), findsOneWidget);
    await tester.tap(find.text('Confirm visit'));
    await tester.pumpAndSettle();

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

  testWidgets('PhoneVerificationScreen shows red inline error for wrong OTP',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const PhoneVerificationScreen(),
      ),
    );
    await tester.pump();

    final fields = find.byType(TextField);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(fields.at(i), '9');
    }
    await tester.pump();

    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect code. Try again.'), findsOneWidget);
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

    expect(find.text('11 homes'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Listing type'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    search.updateQuery('nonexistent-locality-xyz');
    await tester.pumpAndSettle();
    expect(find.text('No results found'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('11 homes'), findsOneWidget);
  });

  testWidgets('UserProfileScreen opens Log out confirmation dialog',
      (tester) async {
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
    appRouter.go(RoutePaths.home);
    await tester.pumpWidget(const KirayaCentralApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('3 listings saved'), findsOneWidget);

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
    final result = await auth.sendForgotPassword('test@example.com');
    expect(result, isFalse);
    expect(auth.errorMessage.value, isNotNull);
  });
}


class _MemorySessionStorage extends SecureStorageService {
  String? _session;

  @override
  Future<String?> readAuthSession() async => _session;

  @override
  Future<void> writeAuthSession(String session) async {
    _session = session;
  }

  @override
  Future<void> clearAuthSession() async {
    _session = null;
  }
}
