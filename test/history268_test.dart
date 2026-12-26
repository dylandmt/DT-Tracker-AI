import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dt_tracker_ai/features/map/data/datasources/map_remote_datasource.dart';

class _Db extends Mock implements FirebaseDatabase {}

class _Auth extends Mock implements FirebaseAuth {}

class _Store extends Mock implements FirebaseFirestore {}

class _Ref extends Mock implements DatabaseReference {}

class _Query extends Mock implements Query {}

class _Snap extends Mock implements DataSnapshot {}

void main() {
  test('UTC boundaries, full days, legacy rows and denied reads', () async {
    final db = _Db(), ref = _Ref();
    final source = MapRemoteDataSourceImpl(
      firestore: _Store(),
      database: db,
      firebaseAuth: _Auth(),
    );
    when(() => db.ref('trackers_history/car')).thenReturn(ref);
    final first = DateTime.utc(2026, 12, 19);
    final last = first
        .add(const Duration(days: 2))
        .subtract(const Duration(milliseconds: 1));
    for (final i in [0, 1]) {
      final day = _Ref(), snap = _Snap();
      when(() => ref.child('2026-12-${19 + i}')).thenReturn(day);
      when(() => snap.value).thenReturn({
        'x': {'datetime': (i == 0 ? first : last).toIso8601String()},
      });
      when(() => day.get()).thenAnswer((_) async => snap);
    }
    final points = await source.getTripPoints(
      trackerId: 'car',
      startDate: first.toLocal(),
      endDate: last.toLocal(),
    );
    expect(points.map((p) => p.timestamp), [first, last]);
    final q = _Query();
    when(() => ref.child('2026-12-19').orderByChild('fixMs')).thenReturn(q);
    when(() => q.startAt(first.millisecondsSinceEpoch)).thenReturn(q);
    when(() => q.endAt(first.millisecondsSinceEpoch)).thenReturn(q);
    when(() => q.equalTo(null)).thenReturn(q);
    when(() => q.get()).thenThrow(StateError('permission denied'));
    await expectLater(
      source.getTripPoints(trackerId: 'car', startDate: first, endDate: first),
      throwsA(isA<Exception>()),
    );
  });
  test('100 devices: indexed hour, legacy data and delayed replay', () async {
    final db = _Db();
    final source = MapRemoteDataSourceImpl(
      firestore: _Store(),
      database: db,
      firebaseAuth: _Auth(),
    );
    final start = DateTime.utc(2026, 12, 19, 10);
    final end = start.add(const Duration(hours: 1));
    var before = 0, after = 0;
    for (var i = 0; i < 100; i++) {
      final ref = _Ref(), day = _Ref();
      when(() => db.ref('trackers_history/$i')).thenReturn(ref);
      when(() => ref.child('2026-12-19')).thenReturn(day);
      final query = _Query(), old = _Query(), range = _Query();
      when(() => day.orderByChild('fixMs')).thenReturn(query);
      when(() => query.equalTo(null)).thenReturn(old);
      when(() => query.startAt(start.millisecondsSinceEpoch)).thenReturn(range);
      when(() => range.endAt(end.millisecondsSinceEpoch)).thenReturn(range);
      final all = <String, Map<String, dynamic>>{};
      for (var k = 0; k < 2880; k++) {
        final time = DateTime.utc(
          2026,
          12,
          19,
          8,
        ).add(Duration(seconds: k * 10));
        all['p$k'] = {
          'datetime': time.toIso8601String(),
          'fixMs': time.millisecondsSinceEpoch,
          'speed': i,
        };
      }
      all['legacy'] = {'ts': start.millisecondsSinceEpoch};
      all['outside'] = {
        'datetime': start
            .subtract(const Duration(seconds: 1))
            .toIso8601String(),
      };
      // Pre-268 records didn't carry the index field.
      before += utf8
          .encode(
            jsonEncode(
              all.map(
                (key, value) => MapEntry(key, Map.of(value)..remove('fixMs')),
              ),
            ),
          )
          .length;
      void stub(Query q, bool legacy) {
        when(() => q.get()).thenAnswer((_) async {
          final data = Map.of(all)
            ..removeWhere((key, v) {
              final ms = v['fixMs'] as int?;
              if (ms == null) return !legacy;
              return legacy ||
                  ms < start.millisecondsSinceEpoch ||
                  ms > end.millisecondsSinceEpoch;
            });
          after += utf8.encode(jsonEncode(data)).length;
          final snap = _Snap();
          when(() => snap.exists).thenReturn(data.isNotEmpty);
          when(() => snap.value).thenReturn(data);
          return snap;
        });
      }

      stub(old, true);
      stub(range, false);
      Future<int> count() async => (await source.getTripPoints(
        trackerId: '$i',
        startDate: start,
        endDate: end,
      )).length;
      expect(await count(), 362);
      if (i == 0) {
        all['late'] = {
          'datetime': end.toIso8601String(),
          'fixMs': end.millisecondsSinceEpoch,
        };
        final measured = after;
        expect(await count(), 363);
        after = measured;
      }
    }
    expect(after, lessThan(before * .19));
    // ignore: avoid_print
    print('DEV268 synthetic JSON bytes before=$before after=$after');
  });
}
