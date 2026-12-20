import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kiraya_central/core/network/api_client.dart';

/// Stands in for the backend: answers like the real API and remembers what was asked.
class FakeServer implements HttpClientAdapter {
  FakeServer() {
    ApiClient.instance = ApiClient(dio: Dio()..httpClientAdapter = this);
  }

  final calls = <RequestOptions>[];

  /// "METHOD /path" -> (status, body), ahead of the standard answers.
  final answers = <String, (int, Object)>{};

  /// Calls that reach the server but whose answer never arrives.
  final lost = <String>{};

  /// Calls whose next answer waits until the completer is done.
  final held = <String, Completer<void>>{};

  Iterable<RequestOptions> to(String methodAndPath) =>
      calls.where((c) => '${c.method} ${c.uri.path}' == methodAndPath);

  static Map<String, dynamic> listing(int id, {String type = 'rent', Map<String, dynamic> extra = const {}}) => {
        'id': id,
        'type': type,
        'title': '$type home $id',
        'location': 'Kondapur, Hyderabad',
        'city': 'Hyderabad',
        'price': type == 'rent' ? 30000 : 14500000,
        'beds': '3',
        'bathroom': '2',
        'area': 1500,
        'sqFootage': 'sq_feet',
        'images': <String>[],
        'telephone': '09876543210',
        ...extra,
      };

  /// My listing rent 5, as the edit form gets it.
  static const ownListing = {
    'form': {
      'type': 'rent',
      'typeOfProperty': 'Farm Shed',
      'headline': 'Old title',
      'description': 'Quiet',
      'streetAddress': 'Road 1',
      'postalAddress': 'Road 1',
      'city': 'Hyderabad',
      'state': 'Telangana',
      'zip': '500084',
      'latitude': '17.4',
      'longitude': '78.3',
      'telephone': '9876543210',
      'price': '25000',
      'priceNegotiable': true,
      'area': '1200',
      'sqFootage': 'sq_yards',
      'beds': '2',
      'bathroom': '2',
      'constructionYear': '2019',
      'carParking': '3',
      'lifts': '1',
      'specialOffer': 'One month free',
      'furnishing': 'semi_furnished',
      'reraNumber': 'P0240001',
      'videoLink': '',
      'possession': 'from',
      'availableFrom': '2027-01-05',
      'contactKind': 'builder',
      'contactName': 'Asha',
      'contactEmail': 'sales@example.test',
      'contactPhone': '9000000002',
    },
    'amenityIds': [4],
    'photos': [
      {'id': 71, 'name': 'a.jpg'},
      {'id': 72, 'name': 'b.jpg'},
    ],
    'videos': [
      {'id': 81},
    ],
  };

  static const user = {'id': 7, 'name': 'Asha Rao', 'email': 'asha@example.test'};

  (int, Object) _answer(RequestOptions r) {
    final query = r.uri.queryParameters;
    switch ('${r.method} ${r.uri.path}') {
      case 'GET /api/mobile/v1/properties':
        // 12 to rent, 1 for sale.
        final type = query['type'];
        final all = [
          if (type != 'sell') for (var i = 1; i <= 12; i++) listing(i),
          if (type != 'rent') listing(1, type: 'sell'),
        ];
        final page = int.parse(query['page'] ?? '1');
        final per = int.parse(query['perPage'] ?? '20');
        return (200, {
          'items': all.skip((page - 1) * per).take(per).toList(),
          'total': all.length,
          'relaxed': <String>[],
          'nearFound': true,
        });
      case 'GET /api/mobile/v1/options':
        return (200, {
          'states': ['Karnataka', 'Telangana'],
          'marketCities': ['Hyderabad', 'Mumbai'],
          'marketFurnishing': ['Furnished', 'Semi-Furnished', 'Unfurnished'],
          'propertyTypes': [
            {'value': 'villa', 'label': 'Villa'},
          ],
          'furnishing': [
            {'value': 'furnished', 'label': 'Furnished'},
          ],
          'amenityGroups': [
            {
              'items': [
                {'id': 4, 'name': 'Lift'},
                {'id': 9, 'name': 'Gym'},
              ],
            },
          ],
        });
      case 'POST /api/register':
        return (201, {'id': 7, 'email': user['email']!});
      case 'POST /api/mobile/v1/auth/login':
        return (200, {'token': 'token-1', 'user': user});
      case 'POST /api/mobile/v1/auth/refresh':
        return (200, {'token': 'token-2', 'user': user});
      case 'GET /api/mobile/v1/me/favourites':
        return (200, {'items': [listing(1), listing(2)]});
      case 'GET /api/mobile/v1/me/profile':
        return (200, {
          'firstName': 'Asha',
          'lastName': 'Rao',
          'phone': '9876543210',
          'address': 'Plot 5',
          'city': 'Hyderabad',
          'state': 'Telangana',
          'zip': '500084',
        });
      case 'GET /api/mobile/v1/me/listings':
        return (200, {
          'items': [
            {'id': 1, 'type': 'rent', 'title': 'Live home', 'status': 1, 'awaitingPayment': false},
            {'id': 2, 'type': 'rent', 'title': 'Unpaid home', 'status': 0, 'awaitingPayment': true},
          ],
          'quota': {'used': 2, 'limit': 2, 'unlimited': false, 'canPublishFree': false, 'feeInr': 250},
        });
      case 'GET /api/mobile/v1/me/visit-requests':
        return (200, {'items': <Object>[]});
      case 'GET /api/market-analysis/areas':
        return (200, ['Gachibowli', 'Kondapur']);
      case 'GET /api/mobile/v1/me/listings/rent/5':
        return (200, ownListing);
      case 'GET /api/mobile/v1/me/managed':
        return (200, {
          'items': [
            {
              'id': 9,
              'service': 'watch',
              'title': 'Villa 12, a project with quite a long name in Kokapet',
              'address': 'Kokapet, Hyderabad',
              'frequency': 'Weekly',
              'thumbnail': null,
              'updates': {'photos': 2, 'reports': 1, 'documents': 0, 'total': 3, 'last': null},
            },
          ],
        });
      case 'GET /api/mobile/v1/me/managed/9':
        return (200, {
          'property': {
            'id': 9,
            'service': 'watch',
            'title': 'Villa 12',
            'address': 'Kokapet, Hyderabad',
            'frequency': 'Weekly',
            'videoLink': 'https://www.youtube.com/watch?v=abc',
          },
          'builder': {'name': 'Ravi', 'company': null, 'phone': '9876543210', 'email': ''},
          'photos': <String>[],
          'media': [
            {'id': 3, 'kind': 'video', 'addedAt': '2026-11-02T10:00:00.000Z', 'url': '/api/files/media/3'},
          ],
        });
      case 'GET /api/mobile/v1/me/properties/watch/9/reports':
        return (200, {
          'items': [
            {'id': 4, 'kind': 'statement', 'title': 'Statement · October 2026', 'publishedAt': '2026-11-01T00:00:00.000Z'},
          ],
        });
      case 'GET /api/mobile/v1/me/properties/watch/9/documents':
        return (200, {
          'items': [
            {'id': 6, 'name': 'Sale agreement.pdf', 'addedAt': '2026-10-01T00:00:00.000Z', 'url': '/api/files/documents/6'},
          ],
        });
      case 'GET /api/mobile/v1/me/reports/4':
        return (200, {
          'id': 4,
          'kind': 'statement',
          'title': 'Statement · October 2026',
          'publishedAt': '2026-11-01T00:00:00.000Z',
          'property': {'type': 'watch', 'id': 9, 'title': 'Villa 12', 'address': 'Kokapet'},
          'data': {'rentReceived': 30000, 'managementFee': 3000, 'paidToOwner': 20000, 'notes': 'All well.'},
          'photos': <Object>[],
        });
    }
    return (200, {'ok': true});
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    // Read to the end, as a real server would: that is what counts as "sent".
    await requestStream?.drain<void>();
    final wait = held.remove('${options.method} ${options.uri.path}');
    if (wait != null) await wait.future;
    if (lost.contains('${options.method} ${options.uri.path}')) {
      throw DioException.receiveTimeout(
        timeout: const Duration(minutes: 2),
        requestOptions: options,
      );
    }
    final (status, body) =
        answers['${options.method} ${options.uri.path}'] ?? _answer(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
