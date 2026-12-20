import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_guards.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/shell/main_navigation_shell.dart';
import 'package:kiraya_central/features/splash/presentation/screens/splash_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/managed_properties_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/managed_property_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/property_papers_screen.dart';
import 'package:kiraya_central/features/managed/presentation/screens/report_screen.dart';
import 'package:kiraya_central/features/services/presentation/screens/rent_estimate_screen.dart';
import 'package:kiraya_central/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:kiraya_central/features/onboarding/presentation/screens/verified_homes_screen.dart';
import 'package:kiraya_central/features/onboarding/presentation/screens/direct_communication_screen.dart';
import 'package:kiraya_central/features/onboarding/presentation/screens/quick_listing_screen.dart';
import 'package:kiraya_central/features/authentication/presentation/screens/login_screen.dart';
import 'package:kiraya_central/features/authentication/presentation/screens/create_account_screen.dart';
import 'package:kiraya_central/features/home/presentation/screens/home_screen.dart';
import 'package:kiraya_central/features/search/presentation/screens/property_search_screen.dart';
import 'package:kiraya_central/features/search/presentation/screens/search_results_screen.dart';
import 'package:kiraya_central/features/search/presentation/screens/property_map_screen.dart';
import 'package:kiraya_central/features/property_details/presentation/screens/rental_property_details_screen.dart';
import 'package:kiraya_central/features/property_details/presentation/screens/sale_property_details_screen.dart';
import 'package:kiraya_central/features/favorites/presentation/screens/saved_properties_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_type_and_basics_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_location_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_price_and_size_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_details_and_amenities_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/property_photos_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/review_and_publish_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/screens/listing_submitted_screen.dart';
import 'package:kiraya_central/features/services/presentation/screens/services_screen.dart';
import 'package:kiraya_central/features/services/presentation/screens/property_management_screen.dart';
import 'package:kiraya_central/features/profile/presentation/screens/guest_profile_screen.dart';
import 'package:kiraya_central/features/profile/presentation/screens/user_profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.splash,
  routes: [
    GoRoute(path: RoutePaths.splash, builder: (context, state) => const SplashScreen()),
    GoRoute(path: RoutePaths.verifiedHomes, builder: (context, state) => const VerifiedHomesScreen()),
    GoRoute(path: RoutePaths.onboarding, builder: (context, state) => const OnboardingScreen()),
    GoRoute(path: RoutePaths.directCommunication, builder: (context, state) => const DirectCommunicationScreen()),
    GoRoute(path: RoutePaths.quickListing, builder: (context, state) => const QuickListingScreen()),
    GoRoute(path: RoutePaths.login, builder: (context, state) => const LoginScreen()),
    GoRoute(path: RoutePaths.createAccount, builder: (context, state) => const CreateAccountScreen()),
    GoRoute(path: RoutePaths.searchResults, builder: (context, state) => const SearchResultsScreen()),
    GoRoute(path: RoutePaths.searchMap, builder: (context, state) => const PropertyMapScreen()),
    GoRoute(path: RoutePaths.rentDetails, builder: (context, state) => const RentalPropertyDetailsScreen()),
    GoRoute(path: RoutePaths.saleDetails, builder: (context, state) => const SalePropertyDetailsScreen()),
    GoRoute(path: RoutePaths.listingType, redirect: requireSignIn, builder: (context, state) => const PropertyTypeAndBasicsScreen()),
    GoRoute(path: RoutePaths.listingLocation, redirect: requireSignIn, builder: (context, state) => const PropertyLocationScreen()),
    GoRoute(path: RoutePaths.listingPrice, redirect: requireSignIn, builder: (context, state) => const PropertyPriceAndSizeScreen()),
    GoRoute(path: RoutePaths.listingDetails, redirect: requireSignIn, builder: (context, state) => const PropertyDetailsAndAmenitiesScreen()),
    GoRoute(path: RoutePaths.listingPhotos, redirect: requireSignIn, builder: (context, state) => const PropertyPhotosScreen()),
    GoRoute(path: RoutePaths.listingReview, redirect: requireSignIn, builder: (context, state) => const ReviewAndPublishScreen()),
    GoRoute(path: RoutePaths.listingSubmitted, redirect: requireSignIn, builder: (context, state) => const ListingSubmittedScreen()),
    GoRoute(path: RoutePaths.services, builder: (context, state) => const ServicesScreen()),
    GoRoute(path: RoutePaths.propertyManagement, builder: (context, state) => const PropertyManagementScreen()),
    GoRoute(path: RoutePaths.rentEstimate, builder: (context, state) => const RentEstimateScreen()),
    GoRoute(path: RoutePaths.managedProperties, redirect: requireSignIn, builder: (context, state) => const ManagedPropertiesScreen()),
    GoRoute(path: RoutePaths.managedProperty, redirect: requireSignIn, builder: (context, state) => ManagedPropertyScreen(id: state.pathParameters['id']!)),
    GoRoute(path: RoutePaths.propertyPapers, redirect: requireSignIn, builder: (context, state) => PropertyPapersScreen(type: state.pathParameters['type']!, id: state.pathParameters['id']!)),
    GoRoute(path: RoutePaths.report, redirect: requireSignIn, builder: (context, state) => ReportScreen(id: state.pathParameters['id']!)),
    GoRoute(path: RoutePaths.guestProfile, builder: (context, state) => const GuestProfileScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainNavigationShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: RoutePaths.home, builder: (context, state) => const HomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: RoutePaths.search, builder: (context, state) => const PropertySearchScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: RoutePaths.saved, builder: (context, state) => const SavedPropertiesScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: RoutePaths.userProfile, builder: (context, state) => const UserProfileScreen())]),
      ],
    ),
  ],
);
