import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:net_monitor/main.dart';
import 'package:net_monitor/models/server_model.dart';

void main() {
  // 1. UNIT TEST: Validate JSON parsing & business logic (Group 4 & 5)
  group('ServerModel Unit Tests', () {
    test('ServerModel.fromJson parses API data and computes status correctly', () {
      final sampleJson = {
        'id': 2,
        'username': 'Bret',
      };

      final server = ServerModel.fromJson(sampleJson);

      expect(server.id, '2');
      expect(server.name, 'SRV-BRET');
      expect(server.ipAddress, '192.168.1.12');
      expect(server.status, 'online');
    });
  });

  // 2. WIDGET TEST: Validate Login -> 2FA flow UI (Group 2, 3 & 5)
  group('Authentication Flow Widget Tests', () {
    testWidgets('Login screen validates credentials and transitions to 2FA',
        (WidgetTester tester) async {
      await tester.pumpWidget(const NetMonitorApp());

      // Verify Login Screen is displayed initially
      expect(find.text('NetMonitor Admin'), findsOneWidget);
      expect(find.text('Continue to 2FA'), findsOneWidget);

      // Tap login button (pre-filled with valid test credentials)
      await tester.tap(find.text('Continue to 2FA'));
      await tester.pumpAndSettle();

      // Verify transition to 2FA PIN verification screen
      expect(find.text('2FA Security Verification'), findsOneWidget);
      expect(find.text('Verify & Unlock Dashboard'), findsOneWidget);
    });
  });
}
