import 'dart:async';

import 'package:dt_tracker_ai/core/security/device_integrity_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('compromised device never starts the application', (
    tester,
  ) async {
    var starts = 0;
    await tester.pumpWidget(
      DeviceIntegrityGate(
        check: () async => true,
        start: () async {
          starts++;
          return const SizedBox();
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(starts, 0);
    expect(find.textContaining('jailbreak'), findsOneWidget);
  });

  testWidgets('failed checks block access until a successful retry', (
    tester,
  ) async {
    var checks = 0;
    await tester.pumpWidget(
      DeviceIntegrityGate(
        check: () async {
          if (checks++ == 0) throw StateError('unavailable');
          return false;
        },
        start: () async => const MaterialApp(home: Text('private')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('private'), findsNothing);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('private'), findsOneWidget);
  });

  testWidgets('resume hides content until checked and blocks on compromise', (
    tester,
  ) async {
    final result = Completer<bool>();
    var checks = 0;
    var starts = 0;
    await tester.pumpWidget(
      DeviceIntegrityGate(
        check: () => checks++ == 0 ? Future.value(false) : result.future,
        start: () async {
          starts++;
          return const MaterialApp(home: Text('private'));
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('private'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('private'), findsNothing);
    result.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('private', skipOffstage: false), findsNothing);
    expect(find.textContaining('jailbreak'), findsOneWidget);
    expect(starts, 1);
  });
}
