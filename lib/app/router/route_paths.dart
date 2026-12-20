class RoutePaths {
  RoutePaths._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String verifiedHomes = '/onboarding/verified-homes';
  static const String directCommunication = '/onboarding/direct-communication';
  static const String quickListing = '/onboarding/quick-listing';
  static const String login = '/login';
  static const String createAccount = '/create-account';
  static const String home = '/home';
  static const String search = '/search';
  static const String searchResults = '/search/results';
  static const String searchMap = '/search/map';
  static const String rentDetails = '/property/rent/:id';
  static const String saleDetails = '/property/sale/:id';
  static const String saved = '/saved';
  static const String listingType = '/listing/type';
  static const String listingLocation = '/listing/location';
  static const String listingPrice = '/listing/price';
  static const String listingDetails = '/listing/details';
  static const String listingPhotos = '/listing/photos';
  static const String listingReview = '/listing/review';
  static const String listingSubmitted = '/listing/submitted';
  static const String services = '/services';
  static const String propertyManagement = '/property-management';
  static const String guestProfile = '/profile/guest';
  static const String userProfile = '/profile';
  static const String rentEstimate = '/rent-estimate';
  static const String managedProperties = '/managed';
  static const String managedProperty = '/managed/:id';
  static const String propertyPapers = '/papers/:type/:id';
  static const String report = '/reports/:id';

  static String papersOf(String type, String id) => '/papers/$type/$id';
}

/// Used by the temporary screen-jump list (concrete paths, :id replaced by 1).
const Map<String, String> kDevScreenRoutes = {
  'Onboarding': '/onboarding',
  'Verified Homes Onboarding': '/onboarding/verified-homes',
  'Direct Owner Communication Onboarding': '/onboarding/direct-communication',
  'Quick Listing Onboarding': '/onboarding/quick-listing',
  'Login Screen': '/login',
  'Create Account': '/create-account',
  'Home Screen': '/home',
  'Property Search': '/search',
  'Search Results': '/search/results',
  'Map View': '/search/map',
  'Rental Property Details': '/property/rent/1',
  'Sale Property Details': '/property/sale/1',
  'Saved Properties': '/saved',
  'Property Type & Basics': '/listing/type',
  'Property Location': '/listing/location',
  'Price & Size': '/listing/price',
  'Property Details & Amenities': '/listing/details',
  'Property Photos': '/listing/photos',
  'Review & Publish': '/listing/review',
  'Listing Submitted': '/listing/submitted',
  'Services': '/services',
  'Property Management': '/property-management',
  'Profile - Guest': '/profile/guest',
  'Profile - Account': '/profile',
  'Rent Estimate': '/rent-estimate',
  'Managed Properties': '/managed',
};
