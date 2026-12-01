import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:projeto_front/core/services/realtime_service.dart';
import 'package:projeto_front/features/admin/presentation/admin_command_center_views.dart';
import 'package:projeto_front/features/auth/presentation/pages/login_page.dart';
import 'package:projeto_front/features/community/data/community_api.dart';
import 'package:projeto_front/features/community/presentation/views/community_hub_view.dart';
import 'package:projeto_front/features/doorman/presentation/pages/doorman_page.dart';
import 'package:projeto_front/features/home/data/home_service.dart';
import 'package:projeto_front/features/home/presentation/pages/home_page.dart';

const List<String> _mobileTestFeatures = [
  'PACKAGES',
  'NOTIFICATIONS',
  'ANNOUNCEMENTS',
  'RESERVATIONS',
  'REPORTS',
  'MARKETPLACE_INTEGRATION',
  'VISITORS',
  'DOORMAN_CHAT',
  'COMMUNITY_TICKETS',
  'POLLS',
  'FINANCIAL',
  'MAINTENANCE',
  'ASSEMBLIES',
  'SMART_LOCKERS',
  'CONCIERGE_OPERATIONS',
  'EMERGENCY_SOS',
];

HomeService _createMobileMockApi() {
  final client = MockClient((req) async {
    final path = req.url.path;
    if (path.endsWith('/users/me')) {
      return http.Response(
        jsonEncode({
          'firstName': 'Samuel',
          'email': 'samuel@gmail.com',
          'unitIdentifier': '1401',
          'sectorName': 'Bloco 2',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.endsWith('/memberships/my') ||
        path.endsWith('/users/me/memberships') ||
        path.endsWith('/users/me/condominiums')) {
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'condominiumId': 1,
            'condominiumName': 'Acqua',
            'authority': 'ROLE_RESIDENT',
            'role': 'ROLE_RESIDENT',
            'status': 'APPROVED',
            'unitIdentifier': '1401',
            'sectorName': 'Bloco 2',
            'hasSeenWelcome': true,
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.endsWith('/condominiums/1')) {
      return http.Response(
        jsonEncode({
          'id': 1,
          'name': 'Acqua',
          'address': 'Rua das Palmeiras, 400',
          'planSelected': true,
          'planName': 'Enterprise',
          'features': _mobileTestFeatures,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.contains('/subscription/access')) {
      return http.Response(
        jsonEncode({
          'status': 'ACTIVE',
          'accessAllowed': true,
          'billingPlanName': 'Enterprise',
          'enabledFeatures': _mobileTestFeatures,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.contains('/admin/audit-logs/stats')) {
      return http.Response(
        jsonEncode({
          'total': 42,
          'byOutcome': {'SUCCESS': 38, 'FAILURE': 4},
          'byCategory': {'ADMIN_OPERATION': 10},
          'bySeverity': {'INFO': 30, 'WARN': 8, 'ERROR': 4, 'CRITICAL': 0},
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.contains('/admin/audit-logs')) {
      return http.Response(
        jsonEncode({'content': [], 'totalElements': 0, 'totalPages': 1}),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.contains('/admin/diagnostics')) {
      return http.Response(
        jsonEncode({
          'overallStatus': 'UP',
          'database': {'status': 'UP', 'latencyMs': 4, 'validationQuery': 'SELECT 1'},
          'jvm': {'heapUsagePercent': 32.0, 'heapUsedMb': 128, 'heapMaxMb': 512, 'nonHeapUsedMb': 64, 'uptimeSeconds': 3600},
          'disk': {'usagePercent': 22.0, 'freeMb': 10240, 'totalMb': 20480},
          'realtime': {'status': 'UP', 'activeConnections': 2, 'connectedUsers': 2, 'connectedCondominiums': 1},
          'caches': [
            {'name': 'users', 'entries': 8},
          ],
          'operationalMetrics': {
            'loginSuccess': 12,
            'loginFailure': 0,
            'reservationCreated': 4,
            'reservationConflict': 0,
            'packageReceived': 6,
            'emergencyTriggered': 0,
            'visitorCheckIn': 5,
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.contains('/admin/permissions-matrix')) {
      return http.Response(
        jsonEncode({
          'roles': [
            {
              'role': 'ROLE_ADMIN',
              'label': 'Administrador',
              'scope': 'Plataforma Global',
              'permissions': ['ALL'],
            },
            {
              'role': 'ROLE_RESIDENT',
              'label': 'Morador',
              'scope': 'Unidade',
              'permissions': ['READ'],
            },
          ],
          'usersByRole': {'ROLE_ADMIN': 1, 'ROLE_RESIDENT': 4},
          'billingPlans': [
            {
              'id': 1,
              'name': 'Essencial',
              'monthlyFee': '99.00',
              'features': [
                {'code': 'PACKAGES', 'name': 'Encomendas'},
              ],
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    if (path.contains('/admin/subscriptions')) {
      return http.Response(
        jsonEncode([]),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response(
      jsonEncode([]),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  return HomeService(token: 'fake-token', client: client);
}

void main() {
  tearDown(() {
    RealtimeService.instance.disconnect();
  });

  group('Mobile UI Responsiveness Tests (360x800 & 390x844)', () {
    testWidgets('LoginPage e modal de servidor renderizam sem overflow em 360x800', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(
            onGoogleLogin: () async {},
            onEmailLogin: ({required email, required password}) async {},
            onSignUp: ({required name, required email, required password}) async {},
            isLoading: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('AdminAuditLogView, AdminDiagnosticsView e AdminPermissionsView renderizam sem overflow em 360x800', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final api = _createMobileMockApi();

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: AdminAuditLogView(api: api))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'AdminAuditLogView overflowed');

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: AdminDiagnosticsView(api: api))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'AdminDiagnosticsView overflowed');

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: AdminPermissionsView(api: api))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'AdminPermissionsView overflowed');
    });

    testWidgets('HomePage mobile (390x844) abre Drawer e navega para Comunidade sem crash/overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final api = _createMobileMockApi();
      await tester.pumpWidget(
        MaterialApp(
          home: HomePage(
            token: 'fake-token',
            userName: 'Samuel',
            userEmail: 'samuel@gmail.com',
            onLogout: () async {},
            reauthenticateWithGoogle: () async => '',
            refreshWithCredentials: (_, __) async {},
            refreshGoogleSession: () async {},
            api: api,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Menu de navegação'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comunidade').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CommunityHubView), findsOneWidget);
    });

    testWidgets('DoormanPage mobile (390x844) abre Drawer e navega para Unidades & Achados sem crash/overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final api = _createMobileMockApi();
      await tester.pumpWidget(
        MaterialApp(
          home: DoormanPage(
            token: 'fake-token',
            userName: 'Porteiro',
            onLogout: () async {},
            api: api,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Menu de navegação'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unidades & Achados').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('CommunityHubView renderiza sem overflow em 360x800', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final api = _createMobileMockApi();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommunityHubView(
              api: CommunityApi(api: api),
              condominiumId: 1,
              canManage: false,
              enabledFeatures: _mobileTestFeatures,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
