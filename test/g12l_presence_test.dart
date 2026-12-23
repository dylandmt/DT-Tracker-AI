import 'package:dt_tracker_ai/features/map/data/models/vehicle_location_model.dart';
import 'package:dt_tracker_ai/features/map/domain/entities/vehicle_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2025);
  final fix = now.subtract(const Duration(minutes: 5));
  final sample = {
    'source': 'jt808',
    'datetime': fix.toIso8601String(),
    'receivedAt': fix.toIso8601String(),
    'speed': 0,
    'online': true,
    'lastHeartbeatAt': now.toIso8601String(),
  };
  VehicleLocationModel read(Map<String, dynamic> data) =>
      VehicleLocationModel.fromVehicleAndTracker(
        vehicleId: 'v',
        vehicleName: 'Test',
        plateNumber: 'x',
        trackerId: 't',
        trackerLiveData: data,
      );

  test('Delayed GPS delivery is not a heartbeat', () {
    final v = read({...sample, 'receivedAt': now.toIso8601String()});
    expect(v.connectionAt(now), TrackerConnection.connected);
  });

  test(
    'Heartbeat changes contact without advancing GPS or replaying speed',
    () {
      final v = read(sample);
      expect(v.lastUpdate, fix);
      expect(v.connectionAt(now), TrackerConnection.resting);
      expect(
        v.connectionAt(now.add(const Duration(seconds: 330))),
        TrackerConnection.delayed,
      );
      expect(
        v.connectionAt(now.add(const Duration(seconds: 390))),
        TrackerConnection.offline,
      );
      final next = v.updateWithTrackerData({...sample, 'speed': 32});
      expect(next.connectionAt(now), TrackerConnection.connected);
      expect(next.connectionAt(fix), TrackerConnection.offline);
      expect(VehicleLocationModel.fromEntity(v).lastCommunicationAt, now);
      expect(
        read({
          ...sample,
          'datetime': now.toIso8601String(),
          'speed': 32,
        }).connectionAt(now),
        TrackerConnection.moving,
      );
      expect(
        v,
        isNot(read({...sample, 'lastHeartbeatAt': fix.toIso8601String()})),
      );
    },
  );
  test(
    'Legacy sources keep their own online flag and invalid contact is ignored',
    () {
      expect(read({...sample, 'source': 'legacy'}).isOnline, isTrue);
      expect(
        read({...sample, 'lastHeartbeatAt': 'bad'}).lastCommunicationAt,
        fix,
      );
      expect(
        read({
          ...sample,
          'lastHeartbeatAt': '2999-01-01T00:00:00Z',
        }).lastCommunicationAt,
        fix,
      );
    },
  );
}
