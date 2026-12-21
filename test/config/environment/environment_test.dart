import 'dart:convert';
import 'dart:io';

import 'package:dt_tracker_ai/config/environment/environment.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> readConfig(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final targets = readConfig('test/config/environment/firebase-targets.json');

  test('all Firebase services use the same backend environment', () {
    final stage = EnvironmentConfig.current.name;
    final target = targets[stage] as Map<String, dynamic>;
    expect(EnvironmentConfig.firebaseAuthTenantId, target['tenant']);
    expect(EnvironmentConfig.firestoreDatabase, target['firestore']);
    expect(
      EnvironmentConfig.realtimeDatabaseUrl,
      'https://${target['rtdb']}.firebaseio.com',
    );
    expect(EnvironmentConfig.storageUrl, 'gs://${target['storage']}');
  });

  test('Flutter only manages Firestore indexes', () {
    expect(readConfig('firebase.json'), {
      'firestore': [
        for (final stage in Environment.values)
          {
            'database': targets[stage.name]['firestore'],
            'indexes': 'firestore.indexes.json',
          },
      ],
    });
  });
}
