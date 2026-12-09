import 'dart:convert';

import 'package:eventhub/controller/accountApi.dart';
import 'package:eventhub/controller/resetController.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final token = List.filled(64, 'a').join();

  test('account requests use the live API field names', () async {
    final bodies = <String, dynamic>{};
    final api = AccountApi(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['content-type'], 'application/json');
        bodies[request.url.pathSegments.last] = jsonDecode(request.body);
        return http.Response(
          '{"success":true}',
          request.url.path.endsWith('register') ? 201 : 200,
        );
      }),
    );

    expect(
      await api.register(
        'Example User',
        'user@example.com',
        'password123',
        'USER',
      ),
      isNull,
    );
    expect(await api.forgotPassword('user@example.com'), isNull);
    expect(await api.resetPassword(token, 'password123'), isNull);
    expect(bodies, {
      'register': {
        'fullName': 'Example User',
        'email': 'user@example.com',
        'password': 'password123',
        'role': 'USER',
      },
      'forgot-password': {'email': 'user@example.com'},
      'reset-password': {'token': token, 'password': 'password123'},
    });
  });

  test('reset surfaces the backend message for an invalid token', () async {
    final api = AccountApi(
      client: MockClient(
        (_) async => http.Response(
          '{"success":false,"error":{"message":"Invalid or expired token"}}',
          400,
        ),
      ),
    );
    expect(
      await api.resetPassword(token, 'password123'),
      'Invalid or expired token',
    );
  });

  test('reset accepts a pasted token and both web link formats', () {
    expect(ResetPasswordController.readToken(' $token '), token);
    expect(
      ResetPasswordController.readToken(
        'https://example.com/reset?token=$token',
      ),
      token,
    );
    expect(
      ResetPasswordController.readToken(
        'https://example.com/#/reset?token=$token',
      ),
      token,
    );
    expect(
      ResetPasswordController.readToken(
        'https://example.com/reset?token=expired',
      ),
      isEmpty,
    );
    expect(
      ResetPasswordController.readToken('https://example.com/reset?token=%ZZ'),
      isEmpty,
    );
  });
}
