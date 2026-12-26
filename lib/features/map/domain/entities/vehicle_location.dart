import 'package:equatable/equatable.dart';

/// Optional values from a single JT808 location report.
typedef TrackerReadings = ({
  double? externalVolts,
  double? satellites,
  double? gsm,
  double? mileageKm,
  double? altitudeMeters,
  double? headingDegrees,
});

/// Represents a vehicle's location on the map with combined vehicle and tracker data.
class VehicleLocationEntity extends Equatable {
  /// Vehicle ID from Firestore
  final String vehicleId;

  /// Vehicle name
  final String vehicleName;

  /// Vehicle plate number
  final String plateNumber;

  /// Vehicle color (for marker customization)
  final String? color;

  /// Primary image URL
  final String? imageUrl;

  /// GPS tracker IMEI
  final String trackerId;

  /// Current latitude
  final double latitude;

  /// Current longitude
  final double longitude;

  /// Current speed in km/h
  final double speed;

  /// Battery level (0-100)
  final int battery;
  final bool hasBattery;
  final TrackerReadings? readings;

  /// Whether the tracker is online
  final bool _reportedOnline;
  final bool hasSpeed;
  final bool hasFixTime;
  final DateTime? lastCommunicationAt;
  final DateTime? lastAuthenticatedAt;
  final DateTime? lastHeartbeatAt;
  final DateTime? positionReceivedAt;

  bool get showLiveSpeed =>
      hasSpeed &&
      hasFixTime &&
      (lastCommunicationAt == null ||
          connection == TrackerConnection.moving ||
          connection == TrackerConnection.stationary);

  TrackerConnection connectionAt(DateTime now) {
    final contact = lastCommunicationAt;
    if (contact == null) {
      return _reportedOnline
          ? (speed > 0
                ? TrackerConnection.moving
                : TrackerConnection.stationary)
          : TrackerConnection.offline;
    }
    final age = now.difference(contact).inMilliseconds;
    if (age < -5000 || age >= 390000) return TrackerConnection.offline;
    if (age >= 330000) return TrackerConnection.delayed;
    if (!hasSpeed || !hasFixTime) return TrackerConnection.connected;
    final fixAge = now.difference(lastUpdate).inMilliseconds;
    if (fixAge < -5000 || fixAge >= 90000) {
      return lastHeartbeatAt == contact &&
              speed == 0 &&
              positionReceivedAt != null &&
              contact.isAfter(positionReceivedAt!) &&
              contact.isAfter(lastUpdate)
          ? TrackerConnection.resting
          : TrackerConnection.connected;
    }
    return speed > 0 ? TrackerConnection.moving : TrackerConnection.stationary;
  }

  TrackerConnection get connection => connectionAt(DateTime.now());
  bool get isOnline => connection != TrackerConnection.offline;

  /// Last update timestamp
  final DateTime lastUpdate;

  const VehicleLocationEntity({
    required this.vehicleId,
    required this.vehicleName,
    required this.plateNumber,
    this.color,
    this.imageUrl,
    required this.trackerId,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.battery,
    this.hasBattery = true,
    this.hasSpeed = true,
    this.hasFixTime = true,
    this.readings,
    required bool isOnline,
    this.lastCommunicationAt,
    this.lastAuthenticatedAt,
    this.lastHeartbeatAt,
    this.positionReceivedAt,
    required this.lastUpdate,
  }) : _reportedOnline = isOnline;

  /// Check if the vehicle is currently moving
  bool get isMoving => connection == TrackerConnection.moving;

  /// Check if the vehicle is idle (online but not moving)
  bool get isIdle =>
      connection == TrackerConnection.stationary ||
      connection == TrackerConnection.resting;

  /// Get vehicle status
  VehicleStatus get status {
    if (!isOnline) return VehicleStatus.offline;
    if (isMoving) return VehicleStatus.moving;
    return VehicleStatus.idle;
  }

  /// Get formatted speed string
  String get formattedSpeed => '${speed.toStringAsFixed(1)} km/h';

  /// Get formatted coordinates
  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  /// Check if battery is low (below 20%)
  bool get isBatteryLow => hasBattery && battery < 20;

  /// Create a copy with updated location data
  VehicleLocationEntity copyWithLocation({
    double? latitude,
    double? longitude,
    double? speed,
    int? battery,
    bool? isOnline,
    DateTime? lastUpdate,
  }) {
    return VehicleLocationEntity(
      vehicleId: vehicleId,
      vehicleName: vehicleName,
      plateNumber: plateNumber,
      color: color,
      imageUrl: imageUrl,
      trackerId: trackerId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      speed: speed ?? this.speed,
      battery: battery ?? this.battery,
      hasSpeed: speed != null || hasSpeed,
      hasFixTime: lastUpdate != null || hasFixTime,
      hasBattery: battery != null || hasBattery,
      readings: readings,
      isOnline: isOnline ?? _reportedOnline,
      lastCommunicationAt: lastCommunicationAt,
      lastAuthenticatedAt: lastAuthenticatedAt,
      lastHeartbeatAt: lastHeartbeatAt,
      positionReceivedAt: positionReceivedAt,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }

  @override
  List<Object?> get props => [
    vehicleId,
    vehicleName,
    plateNumber,
    color,
    imageUrl,
    trackerId,
    latitude,
    longitude,
    speed,
    battery,
    hasBattery,
    hasSpeed,
    hasFixTime,
    readings,
    _reportedOnline,
    lastCommunicationAt,
    lastAuthenticatedAt,
    lastHeartbeatAt,
    positionReceivedAt,
    lastUpdate,
  ];
}

enum TrackerConnection {
  moving,
  stationary,
  resting,
  connected,
  delayed,
  offline,
}

/// Vehicle status enumeration
enum VehicleStatus {
  /// Vehicle is online and moving
  moving,

  /// Vehicle is online but not moving
  idle,

  /// Vehicle tracker is offline
  offline,
}
