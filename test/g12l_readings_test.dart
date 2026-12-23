import 'package:flutter_test/flutter_test.dart';
import 'package:dt_tracker_ai/features/map/data/models/vehicle_location_model.dart';

void main() {
  test('JT808 readings follow each complete live snapshot', () {
    final first = VehicleLocationModel.fromVehicleAndTracker(
      vehicleId: 'v',
      vehicleName: 'car',
      plateNumber: 'demo',
      trackerId: 'device',
      trackerLiveData: {
        'source': 'jt808',
        'externalVolts': 12.92,
        'battery': 0,
        'gsm': 20,
        'satellites': 0,
        'mileageKm': 271.6,
        'headingDegrees': 359,
        'altitudeMeters': 6,
      },
    );
    expect(first.readings?.externalVolts, 12.92);
    expect(first.hasBattery, isTrue);
    expect(first.readings?.satellites, 0);
    expect(first.copyWithLocation().readings, first.readings);
    final second = first.updateWithTrackerData({
      'source': 'jt808',
      'gsm': 34,
      'battery': 101,
      'satellites': 1.5,
    });
    expect(second.hasBattery, isFalse);
    expect(second.readings?.gsm, isNull);
    expect(second.readings?.satellites, isNull);
    expect(second.readings?.externalVolts, isNull);
    expect(first.updateWithTrackerData({'gsm': 10}).readings, isNull);
  });
}
