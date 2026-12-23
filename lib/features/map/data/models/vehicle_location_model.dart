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
    super.readings,
    super.lastCommunicationAt,
    super.positionReceivedAt,
    required super.isOnline,
    required super.lastUpdate,
  });

  static DateTime? _received(Map<dynamic, dynamic> data) {
    final value = data['receivedAt'];
    return data['source'] == 'jt808' && value is String
        ? DateTime.tryParse(value)
        : null;
  }

  static DateTime? _contact(Map<dynamic, dynamic> data) {
    if (data['source'] != 'jt808') return null;
    DateTime? parse(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    final received = _received(data);
    final heartbeat = parse(data['lastHeartbeatAt']);
    if (received == null ||
        heartbeat == null ||
        !heartbeat.isAfter(received) ||
        heartbeat.isAfter(DateTime.now().add(const Duration(seconds: 5)))) {
      return received;
    }
    return heartbeat;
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
    return VehicleLocationModel(
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      plateNumber: plateNumber,
      color: color,
      imageUrl: imageUrl,
      trackerId: trackerId,
      latitude: (trackerLiveData['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (trackerLiveData['lng'] as num?)?.toDouble() ?? 0.0,
      speed: (trackerLiveData['speed'] as num?)?.toDouble() ?? 0.0,
      battery:
          _number(trackerLiveData['battery'], 100, integral: true)?.toInt() ??
          0,
      hasBattery:
          _number(trackerLiveData['battery'], 100, integral: true) != null,
      readings: _readings(trackerLiveData),
      lastCommunicationAt: _contact(trackerLiveData),
      positionReceivedAt: _received(trackerLiveData),
      isOnline: trackerLiveData['online'] as bool? ?? false,
      lastUpdate: trackerLiveData['datetime'] != null
          ? DateTime.parse(trackerLiveData['datetime'] as String)
          : DateTime.now(),
    );
  }

  /// Update location data while preserving vehicle info
  VehicleLocationModel updateWithTrackerData(
    Map<dynamic, dynamic> trackerLiveData,
  ) {
    return VehicleLocationModel(
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      plateNumber: plateNumber,
      color: color,
      imageUrl: imageUrl,
      trackerId: trackerId,
      latitude: (trackerLiveData['lat'] as num?)?.toDouble() ?? latitude,
      longitude: (trackerLiveData['lng'] as num?)?.toDouble() ?? longitude,
      speed: (trackerLiveData['speed'] as num?)?.toDouble() ?? speed,
      battery:
          _number(trackerLiveData['battery'], 100, integral: true)?.toInt() ??
          0,
      hasBattery:
          _number(trackerLiveData['battery'], 100, integral: true) != null,
      readings: _readings(trackerLiveData),
      lastCommunicationAt: _contact(trackerLiveData),
      positionReceivedAt: _received(trackerLiveData),
      isOnline: trackerLiveData['online'] as bool? ?? isOnline,
      lastUpdate: trackerLiveData['datetime'] != null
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
      readings: entity.readings,
      lastCommunicationAt: entity.lastCommunicationAt,
      positionReceivedAt: entity.positionReceivedAt,
      isOnline: entity.isOnline,
      lastUpdate: entity.lastUpdate,
    );
  }
}
