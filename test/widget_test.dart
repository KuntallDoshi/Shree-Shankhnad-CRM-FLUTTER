import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:shree_shankhnad/src/crm_app.dart';
import 'package:shree_shankhnad/src/api_client.dart';
import 'package:shree_shankhnad/src/forms/form_schema.dart';
import 'package:shree_shankhnad/src/pages/report_pages.dart';
import 'package:shree_shankhnad/src/state/crm_state.dart';

void main() {
  testWidgets('production login screen renders without demo access', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ShreeShankhnadCrm());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in securely'), findsOneWidget);
    expect(find.text('User ID or email'), findsOneWidget);
    expect(find.text('Preview workspace'), findsNothing);
    expect(find.textContaining('Use the same credentials'), findsOneWidget);
  });

  test('legacy form fields validate and parse typed values', () {
    const amount = EntryField('amount', 'Amount', numeric: true);
    const email = EntryField('email', 'Email', type: EntryFieldType.email);
    const optionalDate = EntryField(
      'saleDate',
      'Sale date',
      type: EntryFieldType.date,
      required: false,
    );

    expect(amount.validate('1250.50'), isNull);
    expect(amount.parse('1250.50'), 1250.5);
    expect(amount.validate('not a number'), contains('valid number'));
    expect(email.validate('agent@example.com'), isNull);
    expect(email.validate('agent@'), contains('valid email'));
    expect(optionalDate.validate(''), isNull);
    expect(optionalDate.validate('31/10/2026'), contains('YYYY-MM-DD'));
  });

  test('legacy reports catalog contains every recorded report workflow', () {
    expect(reportScreenSpecs, hasLength(25));
    expect(reportSpecFor('Customer Report').keyName, 'customers');
    expect(reportSpecFor('TDS Payment Report').keyName, 'tds-payments');
    expect(
      reportSpecFor('Print Dev. Receipts').keyName,
      'development-receipts',
    );
  });

  test('API client caches GET data and supports a real-time refresh', () async {
    var calls = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        calls += 1;
        return http.Response('{"data":{"value":$calls}}', 200);
      }),
    );

    expect((await api.get('dashboard'))['data']['value'], 1);
    expect((await api.get('dashboard'))['data']['value'], 1);
    expect(calls, 1);
    expect(
      (await api.get('dashboard', forceRefresh: true))['data']['value'],
      2,
    );
    expect(calls, 2);
  });

  test('API client coalesces concurrent identical GET requests', () async {
    var calls = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        calls += 1;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return http.Response('{"data":{"ok":true}}', 200);
      }),
    );

    final responses = await Future.wait([
      api.get('projects?page=1&limit=25'),
      api.get('projects?page=1&limit=25'),
      api.get('projects?page=1&limit=25'),
    ]);
    expect(calls, 1);
    expect(responses.every((response) => response['data']['ok'] == true), true);
  });

  testWidgets('sidebar uses legacy menu names returned by the API', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/navigation')) {
          return http.Response(
            '{"data":['
            '{"id":"1","name":"Dashboard","parentId":"0"},'
            '{"id":"2","name":"Masters","parentId":"0"},'
            '{"id":"3","name":"Payment Options","parentId":"2"},'
            '{"id":"4","name":"Agents","parentId":"0"},'
            '{"id":"41","name":"Manage Agents","parentId":"4"},'
            '{"id":"42","name":"Direct Downline","parentId":"4"},'
            '{"id":"43","name":"Team List View","parentId":"4"},'
            '{"id":"44","name":"Team Tree View","parentId":"4"},'
            '{"id":"45","name":"Manage Customers","parentId":"4"},'
            '{"id":"5","name":"Transactions","parentId":"0"},'
            '{"id":"51","name":"New Booking","parentId":"5"},'
            '{"id":"52","name":"Pending Amounts","parentId":"5"}'
            ']}',
            200,
          );
        }
        if (request.url.path.endsWith('/dashboard')) {
          return http.Response(
            '{"data":{"metrics":{},"recentBookings":[],"plotStatus":[]}}',
            200,
          );
        }
        return http.Response('{"data":[]}', 200);
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CrmShell(
          api: api,
          user: const {'name': 'Admin', 'role': 'admin'},
          onLogout: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Masters'), findsOneWidget);
    expect(find.text('Payment Options'), findsNothing);
    await tester.tap(find.text('Masters'));
    await tester.pumpAndSettle();
    expect(find.text('Payment Options'), findsOneWidget);
    expect(find.text('Agents'), findsOneWidget);
    expect(find.text('Manage Agents'), findsNothing);
    await tester.tap(find.text('Agents'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Agents'), findsOneWidget);
    expect(find.text('Manage Customers'), findsOneWidget);
    expect(find.text('Direct Downline'), findsNothing);
    expect(find.text('Team List View'), findsNothing);
    expect(find.text('Team Tree View'), findsNothing);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('New Booking'), findsNothing);
    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();
    expect(find.text('New Booking'), findsOneWidget);
    expect(find.text('Pending Amounts'), findsOneWidget);
  });

  test('CrmState persists token across refresh and clears on logout', () async {
    final storage = <String, String>{};
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response(
            '{"token":"tok-123","user":{"id":"A1","name":"Admin","role":"admin"},"meta":{"readOnly":false}}',
            200,
          );
        }
        if (request.url.path.endsWith('/auth/me')) {
          expect(request.headers['authorization'], 'Bearer tok-123');
          return http.Response(
            '{"data":{"id":"A1","name":"Admin","role":"admin"},"meta":{"readOnly":true}}',
            200,
          );
        }
        return http.Response('{"data":[]}', 200);
      }),
    );

    final state = CrmState(
      api: api,
      readToken: (k) => storage[k],
      writeToken: (k, v) => storage[k] = v,
      clearToken: storage.remove,
    );
    await api.login('A1', 'secret');
    state.completeLogin({'id': 'A1', 'name': 'Admin', 'role': 'admin'});
    expect(storage.values.single, 'tok-123');

    final restored = CrmState(
      api: ApiClient(
        client: MockClient((request) async {
          expect(request.headers['authorization'], 'Bearer tok-123');
          return http.Response(
            '{"data":{"id":"A1","name":"Admin","role":"admin"},"meta":{"readOnly":true}}',
            200,
          );
        }),
      ),
      readToken: (k) => storage[k],
      writeToken: (k, v) => storage[k] = v,
      clearToken: storage.remove,
    );
    expect(restored.restoring, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(restored.isSignedIn, isTrue);
    expect(restored.user?['id'], 'A1');
    expect(restored.user?['readOnly'], isTrue);

    restored.logout();
    expect(restored.isSignedIn, isFalse);
    expect(storage, isEmpty);
  });

  test('CrmState clears saved token when /auth/me returns 401', () async {
    final storage = <String, String>{'shree_shankhnad_auth_token': 'expired'};
    final state = CrmState(
      api: ApiClient(
        client: MockClient(
          (_) async =>
              http.Response('{"error":{"message":"Token expired"}}', 401),
        ),
      ),
      readToken: (k) => storage[k],
      writeToken: (k, v) => storage[k] = v,
      clearToken: storage.remove,
    );
    await Future<void>.delayed(Duration.zero);
    expect(state.isSignedIn, isFalse);
    expect(state.restoring, isFalse);
    expect(state.restoreError, isNull);
    expect(storage, isEmpty);
  });

  test('CrmState preserves saved token on temporary server error', () async {
    final storage = <String, String>{'shree_shankhnad_auth_token': 'valid'};
    final state = CrmState(
      api: ApiClient(
        client: MockClient(
          (_) async =>
              http.Response('{"error":{"message":"Temporarily down"}}', 503),
        ),
      ),
      readToken: (k) => storage[k],
      writeToken: (k, v) => storage[k] = v,
      clearToken: storage.remove,
    );
    await Future<void>.delayed(Duration.zero);
    expect(state.isSignedIn, isFalse);
    expect(state.restoreError, 'Temporarily down');
    expect(storage['shree_shankhnad_auth_token'], 'valid');
  });
}
