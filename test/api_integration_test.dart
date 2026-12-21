import 'dart:async';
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
import 'package:kiraya_central/features/managed/data/models/managed_models.dart';
import 'package:kiraya_central/features/managed/data/models/report_sections.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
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

  group('one phone, two people', () {
    Future<void> signInAsBala() async {
      server.answers['POST $_v1/auth/login'] = (200, {
        'token': 'token-b',
        'user': {'id': 8, 'name': 'Bala', 'email': 'bala@example.test'},
      });
      await signIn();
    }

    test("a listing draft comes back for its writer and is never shown to someone else", () async {
      await signIn();
      final wizard = Get.find<PropertyListingController>();
      await settle();
      wizard.edit((d) => d.copyWith(title: "Asha's villa"));
      auth().logout();
      await settle();
      final asha = {...server.answers};
      await signInAsBala();
      expect((wizard.draft.value.title, wizard.draft.value.contactName), ('', 'Bala'));
      auth().logout();
      server.answers
        ..clear()
        ..addAll(asha);
      await signIn();
      expect(wizard.draft.value.title, "Asha's villa");
    });

    test('what was still loading at sign-out is dropped', () async {
      await signIn();
      final listings = server.held['GET $_v1/me/listings'] = Completer();
      final saved = server.held['GET $_v1/me/favourites'] = Completer();
      final profile = Get.find<ProfileController>();
      final favourites = Get.find<FavoritesController>();
      final loads = Future.wait([profile.load(), favourites.load()]);
      await settle();
      auth().logout();
      listings.complete();
      saved.complete();
      await loads;
      expect(profile.profile.value, isNull);
      expect(profile.myListings, isEmpty);
      expect(favourites.savedListings, isEmpty);
    });
  });

  group('search', () {
    test('"See all" starts clean, around a place only when asked', () async {
      final search = Get.find<PropertySearchController>()..setBhkFilter('2');
      search.browse('Buy', near: 'Hyderabad');
      await settle();
      expect(server.to('GET $_v1/properties').last.uri.queryParameters, containsPair('near', 'Hyderabad'));
      search.browse('Buy');
      await settle();
      final asked = server.to('GET $_v1/properties').last.uri.queryParameters;
      expect(asked['type'], 'sell');
      expect(asked.keys, isNot(anyOf(contains('near'), contains('beds'))));
    });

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
      expect(empty.problemIn(3), 'Enter the price in whole rupees');
      // "25000.00" must never go out as 25,00,000.
      expect(full.copyWith(price: '25000.00').problemIn(3), 'Enter the price in whole rupees');
      expect(full.copyWith(area: '266.67').problemIn(3), 'Enter the area as a whole number');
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
      // Nothing is left in the form to publish a second time.
      expect(w.draft.value.title, '');
    });

    test('a refusal is shown and nothing is lost', () async {
      server.answers['POST $_v1/me/listings'] = (400, {'error': 'Choose a property type'});
      final w = wizard()..edit((_) => full.copyWith(photos: [photo.path]));
      expect(await w.publishListing(), isFalse);
      expect(w.validationError.value, 'Choose a property type');
      expect(w.draft.value.title, 'Villa');
    });

    test('an answer lost after sending does not invite a second copy', () async {
      server.lost.add('POST $_v1/me/listings');
      final w = wizard()..edit((_) => full.copyWith(photos: [photo.path]));
      expect(await w.publishListing(), isFalse);
      expect(w.validationError.value, contains('check My listings before trying again'));
    });

    test("a new address never keeps the old one's PIN code", () async {
      final w = wizard()..edit((_) => full);
      await w.pickAddress(const PlaceSuggestion(
        id: '1',
        label: 'Bandra West',
        place: PlaceDetails(address: 'Bandra West', city: 'Mumbai', state: 'Maharashtra', zip: '', lat: 19, lng: 72),
      ));
      expect((w.draft.value.city, w.draft.value.zip), ('Mumbai', ''));
      expect(w.draft.value.problemIn(2), 'Enter a 6-digit PIN code');
    });

    test('a video over 50 MB is refused before it is uploaded', () async {
      final big = File('${photo.parent.path}/tour.mp4')..openSync(mode: FileMode.write).truncateSync(51 * 1024 * 1024);
      final w = PropertyListingController(pickVideo: () async => big.path);
      await w.addVideo();
      expect(w.draft.value.videos, isEmpty);
      expect(w.validationError.value, contains('50 MB'));
    });

    group('editing', () {
      const url = '$_v1/me/listings/rent/5';

      test('sends back what the form does not show, and swaps photos after saving', () async {
        server.answers['PUT $url'] = (200, {'type': 'sell', 'id': 12, 'uploadErrors': <String>[]});
        final w = wizard();
        expect(await w.startEditing('rent', '5'), isNull);
        expect((w.draft.value.propertyType, w.draft.value.bhk, w.draft.value.postalAddress), ('Farm Shed', '2', ''));
        w
          ..edit((d) => d.copyWith(title: 'New title', listingType: PropertyDraft.forSale))
          ..removeSavedPhoto(71)
          ..removeSavedVideo(81);
        await w.addPhotos();
        expect(await w.saveEdits(), (message: 'Changes saved', complete: true));

        final form = server.to('PUT $url').single.data as FormData;
        final sent = Map.fromEntries(form.fields);
        final was = FakeServer.ownListing['form']! as Map<String, Object>;
        for (final key in [
          'carParking', 'lifts', 'specialOffer', 'reraNumber', 'possession', 'availableFrom',
          'contactKind', 'contactEmail', 'contactPhone', 'telephone', 'price', 'area', 'sqFootage',
          'beds', 'bathroom', 'furnishing', 'state', 'zip', 'latitude', 'longitude', 'constructionYear',
        ]) {
          expect(sent[key], was[key], reason: key);
        }
        expect(
          [sent['headline'], sent['type'], sent['priceNegotiable'], sent['typeOfProperty'], sent['propertyTypeOther']],
          ['New title', 'sell', 'on', 'other', 'Farm Shed'],
        );
        expect([for (final f in form.files) f.key], ['photos']);
        // The listing moved to sale 12, so that is where the old files are removed.
        expect(
          [for (final c in server.calls.where((c) => c.method == 'DELETE')) c.uri.path],
          ['$_v1/me/listings/sell/12/photos/71', '$_v1/me/listings/sell/12/videos/81'],
        );
        expect(w.editing.value, isNull);
      });

      test('a refusal keeps the edit open; a photo that stays is mentioned', () async {
        server.answers['PUT $url'] = (400, {'error': 'Enter a 10-digit phone number'});
        final w = wizard();
        await w.startEditing('rent', '5');
        w.removeSavedPhoto(71);
        expect(await w.saveEdits(), isNull);
        expect(w.validationError.value, 'Enter a 10-digit phone number');
        expect(w.editing.value, isNotNull);

        server.answers['PUT $url'] = (200, {'type': 'rent', 'id': 5, 'uploadErrors': <String>[]});
        server.answers['DELETE $url/photos/71'] = (409, {'error': 'A listing needs at least one photo.'});
        expect(await w.saveEdits(), (message: 'Saved, but: A listing needs at least one photo.', complete: false));
      });

      test('opens for the person who asked, or not at all', () async {
        await signIn();
        final w = Get.find<PropertyListingController>();
        await settle();
        final answer = server.held['GET $url'] = Completer();
        final opening = w.startEditing('rent', '5');
        await settle();
        auth().logout();
        answer.complete();
        expect(await opening, contains('signed out'));
        expect((w.editing.value, w.draft.value.title), (null, ''));
      });

      test('being signed out meanwhile keeps the new listing that was waiting', () async {
        await signIn();
        final w = Get.find<PropertyListingController>();
        await settle();
        w.edit((d) => d.copyWith(title: 'Half written'));
        await w.startEditing('rent', '5');
        auth().logout();
        await settle();
        await signIn();
        expect((w.editing.value, w.draft.value.title), (null, 'Half written'));
      });

      test('values the form cannot show go back unchanged', () {
        PropertyDraft read(Map<String, Object> form) =>
            PropertyDraft.fromListing({
              'form': {...FakeServer.ownListing['form']! as Map<String, Object>, ...form},
            });
        final odd = read({'beds': '7', 'typeOfProperty': 'Plot'});
        expect(odd.toFields()['beds'], '7');
        expect((odd.toFields()['typeOfProperty'], odd.toFields()['propertyTypeOther']), ('other', 'Plot'));
        final picked = odd.copyWith(propertyType: 'Villa').toFields();
        expect((picked['typeOfProperty'], picked.containsKey('propertyTypeOther')), ('villa', false));
      });

      test('a new listing being written is still there afterwards', () async {
        final w = wizard()..edit((_) => full);
        await w.startEditing('rent', '5');
        expect(w.draft.value.title, 'Old title');
        w.stopEditing();
        expect(w.draft.value.title, 'Villa');
        expect(w.draft.value.kept, isEmpty);
      });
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
        expect(result.paid, isFalse);
        expect(result.message, startsWith('Payment cancelled.'));
        expect(server.to('POST $_v1/payments/verify'), isEmpty);
      });

      test('money taken but not confirmed never reads as "try again"', () async {
        final w = wizard(checkout: (_) async => done);
        server.lost.add('POST $_v1/payments/verify');
        final result = await w.payFee('rent', '2');
        expect((result.paid, result.pending), (false, true));
        expect(result.message, contains('Do not pay again'));
      });

      test('a checkout closed by mistake opens again while the server holds the order', () async {
        const pay = 'POST $_v1/me/listings/rent/2/payment';
        server.answers[pay] = (200, {'orderId': 'order-1'});
        final opened = <Object?>[];
        final w = wizard(checkout: (order) async {
          opened.add(order['orderId']);
          return null;
        });
        await w.payFee('rent', '2');
        // Offline in between: the order is still remembered.
        server.lost.add(pay);
        await w.payFee('rent', '2');
        server.lost.clear();
        server.answers[pay] = (409, {'error': 'In progress.', 'code': 'payment-in-progress'});
        await w.payFee('rent', '2');
        expect(opened, ['order-1', 'order-1']);
      });

      test('an already paid listing is fine; one mid-payment says to wait', () async {
        server.answers['POST $_v1/me/listings/rent/2/payment'] =
            (409, {'error': 'Already paid', 'code': 'already-paid'});
        expect((await wizard().payFee('rent', '2')).paid, isTrue);
        server.answers['POST $_v1/me/listings/rent/2/payment'] =
            (409, {'error': 'A payment is in progress.', 'code': 'payment-in-progress'});
        expect((await wizard().payFee('rent', '2')).message, 'A payment is in progress.');
      });
    });
  });

  test('a callback tells the team which service, in its own code', () async {
    final services = Get.find<ServicesController>();
    await services.requestCallback('Tenant finding', name: 'Asha', phone: '9876543210');
    await services.requestCallback('Property management', name: 'Asha', phone: '9876543210');
    expect(
      [for (final c in server.to('POST $_v1/enquiries')) (c.data as Map)['service']],
      ['tenant-finding', null],
    );
  });

  test('a plain date in a report stays on its day, whatever the time zone', () {
    expect(dayLabel('2026-03-14'), '14 Mar 2026');
    expect(dayLabel('2026-03-14T00:00:00.000Z'), '14 Mar 2026');
    expect(dayLabel(''), '');
  });

  group("a monthly statement's last line", () {
    String? last(int received, int fee, int paid) => reportSections('statement', {
          'rentReceived': received,
          'managementFee': fee,
          'paidToOwner': paid,
        }).firstWhere((s) => s.title == 'Summary').rows.map((r) => '${r.$1} ${r.$2}').last;

    test('says who owes whom', () {
      expect(last(30000, 3000, 20000), 'Still to be paid to you ₹7,000');
      expect(last(30000, 3000, 27000), 'Paid to you ₹27,000');
      expect(last(30000, 3000, 30000), 'Paid in advance ₹3,000');
      // An empty month with a fee: the owner owes it, nothing was "paid in advance".
      expect(last(0, 3000, 0), 'Due from you ₹3,000');
      expect(last(0, 3000, 1000), 'Total due from you ₹4,000');
    });
  });
}
