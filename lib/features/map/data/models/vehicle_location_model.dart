import '../../domain/entities/vehicle_location.dart';

/// Model for VehicleLocationEntity with serialization
class VehicleLocationModel extends VehicleLocationEntity {
  const VehicleLocationModel({
    required super.vehicleId,
    required super.vehicleName,
    required super.plateNumber,
    super.color,
    super.imageUrl,
    required super.trackerId,
    required super.latitude,
    required super.longitude,
    required super.speed,
    required super.battery,
    super.hasBattery,
    super.hasSpeed,
    super.hasFixTime,
    super.readings,
    super.lastCommunicationAt,
    super.lastAuthenticatedAt,
    super.lastHeartbeatAt,
    super.positionReceivedAt,
    required super.isOnline,
    required super.lastUpdate,
  });

  static final _wireTime = RegExp(
    r'^\d{4}-\d{2}-\d{2}T(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d{1,6})?(?:Z|[+-](?:[01]\d|2[0-3]):[0-5]\d)$',
  );

  static DateTime? _time(Object? value) {
    if (value is! String || !_wireTime.hasMatch(value)) return null;
    // DateTime.tryParse normalizes calendar overflow such as February 30.
    final date = value.substring(0, 10);
    final day = DateTime.tryParse(date);
    if (day == null || !day.toIso8601String().startsWith(date)) return null;
    return DateTime.tryParse(value);
  }

  static DateTime? _received(Map<dynamic, dynamic> data) =>
      data['source'] == 'jt808' ? _time(data['receivedAt']) : null;

  static DateTime? _signal(Map<dynamic, dynamic> data, String key) {
    if (data['source'] != 'jt808') return null;
    final value = _time(data[key]);
    if (value == null ||
        value.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      return null;
    }
    return value;
  }

  static DateTime? _contact(Map<dynamic, dynamic> data) {
    var latest = _received(data);
    for (final key in ['lastHeartbeatAt', 'lastAuthenticatedAt']) {
      final value = _signal(data, key);
      if (value != null && (latest == null || value.isAfter(latest))) {
        latest = value;
      }
    }
    return latest;
  }

  static double? _number(Object? value, double max, {bool integral = false}) {
    if (value is! num ||
        !value.isFinite ||
        value < 0 ||
        value > max ||
        (integral && value % 1 != 0)) {
      return null;
    }
    return value.toDouble();
  }

  static TrackerReadings? _readings(Map<dynamic, dynamic> data) {
    if (data['source'] != 'jt808') return null;
    return (
      externalVolts: _number(data['externalVolts'], 655.35),
      satellites: _number(data['satellites'], 255, integral: true),
      gsm: _number(data['gsm'], 33, integral: true),
      mileageKm: _number(data['mileageKm'], 429496729.5),
      altitudeMeters: _number(data['altitudeMeters'], 65535, integral: true),
      headingDegrees: _number(data['headingDegrees'], 359, integral: true),
    );
  }

  /// Create from vehicle data and tracker live data
  factory VehicleLocationModel.fromVehicleAndTracker({
    required String vehicleId,
    required String vehicleName,
    required String plateNumber,
    String? color,
    String? imageUrl,
    required String trackerId,
    required Map<dynamic, dynamic> trackerLiveData,
  }) {
    final jt = trackerLiveData['source'] == 'jt808';
    final fix = _time(trackerLiveData['datetime']);
    final measured = _number(trackerLiveData['speed'], 6553.5);
    return VehicleLocationModel(
      hasSpeed: !jt || measured != null,
      hasFixTime: !jt || fix != null,
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      plateNumber: plateNumber,
      color: color,
      imageUrl: imageUrl,
      trackerId: trackerId,
      latitude: (trackerLiveData['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (trackerLiveData['lng'] as num?)?.toDouble() ?? 0.0,
      speed: jt
          ? measured ?? 0
          : (trackerLiveData['speed'] as num?)?.toDouble() ?? 0.0,
      battery:
          _number(trackerLiveData['battery'], 100, integral: true)?.toInt() ??
          0,
      hasBattery:
          _number(trackerLiveData['battery'], 100, integral: true) != null,
      readings: _readings(trackerLiveData),
      lastCommunicationAt: _contact(trackerLiveData),
      lastAuthenticatedAt: _signal(trackerLiveData, 'lastAuthenticatedAt'),
      lastHeartbeatAt: _signal(trackerLiveData, 'lastHeartbeatAt'),
      positionReceivedAt: _received(trackerLiveData),
      isOnline: jt ? false : trackerLiveData['online'] as bool? ?? false,
      lastUpdate: jt
          ? fix ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
          : trackerLiveData['datetime'] != null
          ? DateTime.parse(trackerLiveData['datetime'] as String)
          : DateTime.now(),
    );
  }

  /// Update location data while preserving vehicle info
  VehicleLocationModel updateWithTrackerData(
    Map<dynamic, dynamic> trackerLiveData,
  ) {
    final jt = trackerLiveData['source'] == 'jt808';
    final fix = _time(trackerLiveData['datetime']);
    final measured = _number(trackerLiveData['speed'], 6553.5);
    return VehicleLocationModel(
      hasSpeed: !jt || measured != null,
      hasFixTime: !jt || fix != null,
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      plateNumber: plateNumber,
      color: color,
      imageUrl: imageUrl,
      trackerId: trackerId,
      latitude: (trackerLiveData['lat'] as num?)?.toDouble() ?? latitude,
      longitude: (trackerLiveData['lng'] as num?)?.toDouble() ?? longitude,
      speed: jt
          ? measured ?? 0
          : (trackerLiveData['speed'] as num?)?.toDouble() ?? speed,
      battery:
          _number(trackerLiveData['battery'], 100, integral: true)?.toInt() ??
          0,
      hasBattery:
          _number(trackerLiveData['battery'], 100, integral: true) != null,
      readings: _readings(trackerLiveData),
      lastCommunicationAt: _contact(trackerLiveData),
      lastAuthenticatedAt: _signal(trackerLiveData, 'lastAuthenticatedAt'),
      lastHeartbeatAt: _signal(trackerLiveData, 'lastHeartbeatAt'),
      positionReceivedAt: _received(trackerLiveData),
      isOnline: jt ? false : trackerLiveData['online'] as bool? ?? isOnline,
      lastUpdate: jt
          ? fix ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
          : trackerLiveData['datetime'] != null
          ? DateTime.parse(trackerLiveData['datetime'] as String)
          : lastUpdate,
    );
  }

  /// Create from entity
  factory VehicleLocationModel.fromEntity(VehicleLocationEntity entity) {
    return VehicleLocationModel(
      vehicleId: entity.vehicleId,
      vehicleName: entity.vehicleName,
      plateNumber: entity.plateNumber,
      color: entity.color,
      imageUrl: entity.imageUrl,
      trackerId: entity.trackerId,
      latitude: entity.latitude,
      longitude: entity.longitude,
      speed: entity.speed,
      battery: entity.battery,
      hasBattery: entity.hasBattery,
      hasSpeed: entity.hasSpeed,
      hasFixTime: entity.hasFixTime,
      readings: entity.readings,
      lastCommunicationAt: entity.lastCommunicationAt,
      lastAuthenticatedAt: entity.lastAuthenticatedAt,
      lastHeartbeatAt: entity.lastHeartbeatAt,
      positionReceivedAt: entity.positionReceivedAt,
      isOnline: entity.isOnline,
      lastUpdate: entity.lastUpdate,
    );
  }
}
