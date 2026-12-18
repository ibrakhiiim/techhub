import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:techhub/services/api_service.dart';
import 'package:techhub/utils/error_messages.dart';

void main() {
  test('broken product is skipped, the rest of the list survives', () async {
    final client = MockClient((request) async => http.Response(
          jsonEncode({
            'products': [
              {'id': 1, 'title': 'OK', 'price': 10},
              {'title': 'no id', 'price': 5},
            ],
          }),
          200,
        ));

    final products = await ApiService(client: client).fetchByCategory('smartphones');
    expect(products.length, 1);
    expect(products.first.title, 'OK');
  });

  test('one failed category does not break the catalog', () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('laptops')) {
        return http.Response('error', 500);
      }
      return http.Response(
        jsonEncode({
          'products': [
            {'id': request.url.path.length, 'price': 1},
          ],
        }),
        200,
      );
    });

    final result = await ApiService(client: client).fetchTechProducts();
    expect(result.failedCategories, ['laptops']);
    expect(result.products.length, 3);
  });

  test('all categories failed → exception for the error screen', () async {
    final client = MockClient((request) async => http.Response('error', 500));
    await expectLater(
      ApiService(client: client).fetchTechProducts(),
      throwsA(isA<ApiException>()),
    );
  });

  test('no internet (SocketException) → understandable ApiException', () async {
    final client = MockClient(
      (request) async => throw const SocketException('Network is unreachable'),
    );
    await expectLater(
      ApiService(client: client).fetchProductById(1),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('Нет подключения к интернету'),
        ),
      ),
    );
  });

  test('expired token → UnauthorizedException', () async {
    final client = MockClient((request) async => http.Response('{}', 401));
    await expectLater(
      ApiService(client: client).fetchCurrentUser('old-token'),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('error messages are different for different problems', () {
    expect(describeError(const FormatException()), contains('некорректные данные'));
    expect(describeError(http.ClientException('offline')), contains('интернет'));
    expect(describeError(const ApiException('Свой текст')), 'Свой текст');
  });
}
