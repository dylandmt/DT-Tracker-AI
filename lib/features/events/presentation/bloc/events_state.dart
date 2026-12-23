part of 'events_bloc.dart';

class EventsState extends Equatable {
  final bool isLoading;
  final List<TrackerEventEntity> events;
  final Map<String, VehicleEntity> vehicles;
  final bool loadFailed;
  final bool updateFailed;

  const EventsState({
    this.isLoading = false,
    this.events = const [],
    this.vehicles = const {},
    this.loadFailed = false,
    this.updateFailed = false,
  });

  EventsState copyWith({
    bool? isLoading,
    List<TrackerEventEntity>? events,
    Map<String, VehicleEntity>? vehicles,
    bool? loadFailed,
    bool updateFailed = false,
  }) => EventsState(
    isLoading: isLoading ?? this.isLoading,
    events: events ?? this.events,
    vehicles: vehicles ?? this.vehicles,
    loadFailed: loadFailed ?? this.loadFailed,
    updateFailed: updateFailed,
  );

  @override
  List<Object?> get props => [
    isLoading,
    events,
    vehicles,
    loadFailed,
    updateFailed,
  ];
}
