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
