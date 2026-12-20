import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide FormData;
import 'package:kiraya_central/app/bindings/app_bindings.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:material_ui/material_ui.dart' show RangeValues;

import 'support/fake_server.dart';

const _v1 = '/api/mobile/v1';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeServer server;

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

  setUp(() {
    Get.reset();
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeServer();
    AppBindings().dependencies();
  });
  tearDown(Get.reset);

  AuthController auth() => Get.find<AuthController>();
  Future<void> signIn() async {
    expect(
      await auth().loginWithEmail(emailInput: 'asha@example.test', passwordInput: 'pw'),
      isTrue,
    );
    await settle();
  }

  group('signing in', () {
    test('the token goes out with later calls, and not after logging out', () async {
      await signIn();
      expect(server.to('GET $_v1/me/profile').last.headers['Authorization'], 'Bearer token-1');
      auth().logout();
      await Get.find<PropertySearchController>().fetchResults(reset: true);
      expect(server.calls.last.headers.containsKey('Authorization'), isFalse);
    });

    test('a new account is signed in with the password exactly as typed', () async {
      auth()
        ..setFirstName('Asha')
        ..setLastName('Rao')
        ..setEmail('asha@example.test')
        ..setPassword(' spaced pw ');
      expect(await auth().registerAccount(), isTrue);
      expect((server.to('POST /api/register').single.data as Map)['password'], ' spaced pw ');
      expect((server.to('POST $_v1/auth/login').single.data as Map)['password'], ' spaced pw ');
      expect(auth().isLoggedIn.value, isTrue);
    });

    test("the server's own words are shown when it refuses", () async {
      server.answers['POST /api/register'] = (400, {'error': 'Enter your last name.', 'field': 'lastName'});
      expect(await auth().registerAccount(), isFalse);
      expect(auth().errorMessage.value, 'Enter your last name.');
      expect(server.to('POST $_v1/auth/login'), isEmpty);
    });

    test('reopening the app stays signed in and renews the token', () async {
      await signIn();
      final reopened = AuthController();
      await reopened.restoreSession();
      expect(reopened.isLoggedIn.value, isTrue);
      expect(reopened.currentUser.value?.email, 'asha@example.test');
      await settle();
      expect(server.to('POST $_v1/auth/refresh').single.headers['Authorization'], 'Bearer token-1');
    });

    test('a refused token signs out and forgets the session', () async {
      await signIn();
      server.answers['GET $_v1/me/profile'] = (401, {'error': 'Please sign in.'});
      await Get.find<ProfileController>().load();
      await settle();
      expect(auth().isLoggedIn.value, isFalse);
      expect(Get.find<ProfileController>().myListings, isEmpty);
      final reopened = AuthController();
      await reopened.restoreSession();
      expect(reopened.isLoggedIn.value, isFalse);
    });

    test('a server fault while opening does not sign anyone out', () async {
      await signIn();
      server.answers['POST $_v1/auth/refresh'] = (500, {'error': 'x'});
      final reopened = AuthController();
      await reopened.restoreSession();
      await settle();
      expect(reopened.isLoggedIn.value, isTrue);
    });
  });

  group('search', () {
    test('every filter reaches the server in its own codes', () async {
      final search = Get.find<PropertySearchController>();
      await settle();
      search
        ..setBhkFilter('4+')
        ..setBathroomsFilter('2')
        ..setFurnishingFilter('Furnished')
        ..togglePropertyType('Villa')
        ..setBudgetRange(const RangeValues(10, 40));
      await settle();
      expect(server.to('GET $_v1/properties').last.uri.queryParameters, {
        'page': '1',
        'perPage': '10',
        'type': 'rent',
        'near': 'Hyderabad',
        'sort': 'newest',
        'propertyType': 'villa',
        'beds': '4,5plus',
        'baths': '2',
        'furnishing': 'furnished',
        'minPrice': '10000',
        'maxPrice': '40000',
      });
    });

    test('no limit is sent for a budget left alone, and sale budgets are in lakhs', () async {
      final search = Get.find<PropertySearchController>();
      await settle();
      expect(server.to('GET $_v1/properties').last.uri.queryParameters.keys,
          isNot(contains('maxPrice')));
      search
        ..setListingTypeFilter('Buy')
        ..setBudgetRange(const RangeValues(10, 100));
      await settle();
      final sent = server.to('GET $_v1/properties').last.uri.queryParameters;
      expect((sent['type'], sent['maxPrice']), ('sell', '10000000'));
    });

    test('pages load one after another until the last', () async {
      final search = Get.find<PropertySearchController>();
      await settle();
      expect((search.results.length, search.totalCount.value, search.hasMore), (10, 12, true));
      await search.loadNextPage();
      expect((search.results.length, search.hasMore), (12, false));
    });

    test('it says so when the server widened the search', () async {
      server.answers['GET $_v1/properties'] = (200, {
        'items': [FakeServer.listing(1)],
        'total': 1,
        'relaxed': ['BHK', 'distance'],
        'nearFound': true,
      });
      final search = Get.find<PropertySearchController>();
      await settle();
      expect(search.notice.value, contains('without your BHK and distance filter'));
    });
  });

  group('a listing', () {
    test('is read in full', () {
      final l = DemoListing.fromJson(FakeServer.listing(3, extra: {
        'beds': 'more_than_5',
        'sqFootage': 'sq_yards',
        'furnishing': 'semi_furnished',
        'constructionYear': 0,
        'carParking': 2,
        'priceNegotiable': true,
        'availableFrom': '2027-01-05T00:00:00.000Z',
      }));
      expect(l.meta, '5+ BHK · 1500 sq yd');
      expect(l.furnishing, 'Semi-furnished');
      expect(l.yearBuilt, '');
      expect(l.parking, '2 spaces');
      expect(l.possession, 'From 5 Jan 2027');
      expect(l.image, '');
      expect(l.locationLine, 'Kondapur, Hyderabad');
      expect(l.latitude, isNull);
      expect(l.isNegotiable, isTrue);
      expect(DemoListing.fromJson(FakeServer.listing(3)).isNegotiable, isFalse);
    });

    test('prices read the Indian way, without rounding lakhs away', () {
      String sale(num p) => DemoListing.formatPrice(p, isSale: true);
      expect([sale(14500000), sale(30000000), sale(6500000), sale(9650000), sale(50000)],
          ['₹1.45 Cr', '₹3 Cr', '₹65 L', '₹96.5 L', '₹50,000']);
      expect(DemoListing.formatPrice(125000), '₹1,25,000/month');
    });
  });

  group('saved homes', () {
    final rent1 = DemoListing.fromJson(FakeServer.listing(1));
    final sell1 = DemoListing.fromJson(FakeServer.listing(1, type: 'sell'));

    test('come from the server, and rent 1 is not sale 1', () async {
      await signIn();
      final favorites = Get.find<FavoritesController>();
      expect(favorites.isSaved(rent1), isTrue);
      expect(favorites.isSaved(sell1), isFalse);
      expect(await favorites.toggleSaved(sell1), isNull);
      expect(server.to('PUT $_v1/me/favourites/sell/1'), hasLength(1));
      expect(await favorites.toggleSaved(rent1), isNull);
      expect(server.to('DELETE $_v1/me/favourites/rent/1'), hasLength(1));
    });

    test('the heart goes back when the server refuses', () async {
      await signIn();
      server.answers['PUT $_v1/me/favourites/sell/1'] = (404, {'error': 'Not found'});
      final favorites = Get.find<FavoritesController>();
      expect(await favorites.toggleSaved(sell1), 'Not found');
      expect(favorites.isSaved(sell1), isFalse);
    });
  });

  group('visits', () {
    test('offer two weeks from today in India', () {
      // 20:00 UTC is already tomorrow in India.
      final dates = PropertyDetailsController.visitDates(DateTime.utc(2026, 12, 30, 20));
      expect(dates, hasLength(14));
      expect(dates.first, DateTime.utc(2026, 12, 31));
      expect(dates.last, DateTime.utc(2027, 1, 13));
    });

    test('are sent to the server', () async {
      final details = PropertyDetailsController();
      final listing = DemoListing.fromJson(FakeServer.listing(1));
      final problem = await details.requestVisit(
        listing,
        name: 'Asha',
        phone: '9876543210',
        date: DateTime.utc(2026, 12, 31),
        slot: 'morning',
      );
      expect(problem, isNull);
      expect(server.to('POST $_v1/listings/rent/1/visits').single.data, {
        'name': 'Asha',
        'phone': '9876543210',
        'preferredOn': '2026-12-31',
        'slot': 'morning',
      });
      expect(details.isVisitScheduled(listing), isTrue);
    });
  });

  group('posting a listing', () {
    const full = PropertyDraft(
      title: 'Villa',
      propertyType: 'Villa',
      bhk: '5+',
      address: 'Road 1',
      city: 'Hyderabad',
      state: 'Telangana',
      zip: '500084',
      price: '25,000',
      area: '1200',
      areaUnit: 'sq yd',
      bathrooms: '3',
      yearBuilt: '2019',
      furnishing: 'Semi',
      amenityIds: {4, 9},
      photos: ['p.jpg'],
      contactPhone: '98765 43210',
    );

    test('each step names what is missing', () {
      const empty = PropertyDraft();
      expect(full.problemIn(1) ?? full.problemIn(2) ?? full.problemIn(3) ?? full.problemIn(5) ?? full.problemIn(6), isNull);
      expect(empty.problemIn(1), 'Give the listing a title');
      expect(empty.problemIn(2), 'Enter the address');
      expect(full.copyWith(zip: '5000').problemIn(2), 'Enter a 6-digit PIN code');
      expect(empty.problemIn(3), 'Enter the price in rupees');
      expect(full.copyWith(yearBuilt: '1700').problemIn(3), startsWith('Enter the year'));
      expect(empty.problemIn(5), 'Add at least one photo');
      expect(full.copyWith(contactPhone: '123').problemIn(6), contains('10 digits'));
    });

    test('goes out in the codes the server takes', () {
      final f = full.toFields();
      expect(
        [f['type'], f['typeOfProperty'], f['beds'], f['price'], f['sqFootage'], f['furnishing'], f['postalAddress']],
        ['rent', 'villa', 'more_than_5', '25000', 'sq_yards', 'semi_furnished', 'Road 1'],
      );
      expect(f.containsKey('latitude'), isFalse);
      final plot = full.copyWith(propertyType: 'Plot').toFields();
      expect([plot['beds'], plot['bathroom'], plot['furnishing']], ['', '', '']);
    });

    test('a draft survives being saved, pin included', () {
      final back = PropertyDraft.fromJson(full.pinnedAt(17.4, 78.3).toJson());
      expect(back.toFields(), full.pinnedAt(17.4, 78.3).toFields());
      expect(back.photos, ['p.jpg']);
    });

    late File photo;
    setUp(() {
      photo = File('${Directory.systemTemp.createTempSync().path}/home.jpg')..writeAsBytesSync([1, 2, 3]);
    });
    tearDown(() => photo.parent.deleteSync(recursive: true));

    PropertyListingController wizard({Future<Map<String, String>?> Function(Map<String, dynamic>)? checkout}) =>
        PropertyListingController(
          pickPhotos: () async => [photo.path],
          checkout: checkout ?? (_) async => null,
        );

    test('uploads the real photos, and says when a fee is due', () async {
      server.answers['POST $_v1/me/listings'] =
          (201, {'id': 12, 'type': 'rent', 'requiresPayment': true, 'uploadErrors': <String>[]});
      final w = wizard()..edit((_) => full.copyWith(photos: []));
      expect(await w.publishListing(), isFalse);
      expect(w.validationError.value, 'Step 5: Add at least one photo');
      await w.addPhotos();
      expect(await w.publishListing(), isTrue);
      final form = server.to('POST $_v1/me/listings').single.data as FormData;
      expect([for (final f in form.files) (f.key, f.value.filename)], [('photos', 'home.jpg')]);
      expect([for (final f in form.fields) if (f.key == 'amenityIds') f.value], ['4', '9']);
      expect(w.created.value!.requiresPayment, isTrue);
    });

    test('a refusal is shown and nothing is lost', () async {
      server.answers['POST $_v1/me/listings'] = (400, {'error': 'Choose a property type'});
      final w = wizard()..edit((_) => full.copyWith(photos: [photo.path]));
      expect(await w.publishListing(), isFalse);
      expect(w.validationError.value, 'Choose a property type');
      expect(w.draft.value.title, 'Villa');
    });

    group('the fee', () {
      const done = {
        'razorpay_order_id': 'o',
        'razorpay_payment_id': 'p',
        'razorpay_signature': 's',
      };

      test('counts as paid only when the server confirms it', () async {
        server.answers['POST $_v1/payments/verify'] = (200, {'status': 'success'});
        final w = wizard(checkout: (_) async => done);
        expect((await w.payFee('rent', '2')).paid, isTrue);
        expect(server.to('POST $_v1/payments/verify').single.data, done);
        for (final status in ['pending', 'failed']) {
          server.answers['POST $_v1/payments/verify'] = (200, {'status': status});
          expect((await w.payFee('rent', '2')).paid, isFalse, reason: status);
        }
      });

      test('closing the checkout pays nothing and verifies nothing', () async {
        final result = await wizard().payFee('rent', '2');
        expect((result.paid, result.message), (false, 'Payment cancelled.'));
        expect(server.to('POST $_v1/payments/verify'), isEmpty);
      });

      test('an already paid listing is fine; one mid-payment says to wait', () async {
        server.answers['POST $_v1/me/listings/rent/2/payment'] =
            (409, {'error': 'Already paid', 'code': 'already-paid'});
        expect((await wizard().payFee('rent', '2')).paid, isTrue);
        server.answers['POST $_v1/me/listings/rent/2/payment'] =
            (409, {'error': 'A payment is in progress.', 'code': 'payment-in-progress'});
        expect(await wizard().payFee('rent', '2'), (paid: false, message: 'A payment is in progress.'));
      });
    });
  });
}
