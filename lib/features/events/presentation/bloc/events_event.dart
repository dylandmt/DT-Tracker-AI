part of 'events_bloc.dart';

sealed class EventsEvent extends Equatable {
  const EventsEvent();

  @override
  List<Object?> get props => [];
}

class EventsSubscriptionRequested extends EventsEvent {
  const EventsSubscriptionRequested();
}

class EventsUpdated extends EventsEvent {
  final List<TrackerEventEntity>? events;
  final String? error;

  const EventsUpdated({this.events, this.error});

  @override
  List<Object?> get props => [events, error];
}

class EventReadRequested extends EventsEvent {
  final List<String> ids;
  const EventReadRequested(this.ids);

  @override
  List<Object?> get props => [ids];
}

class _VehiclesUpdated extends EventsEvent {
  final List<VehicleEntity> vehicles;
  const _VehiclesUpdated(this.vehicles);

  @override
  List<Object?> get props => [vehicles];
}

class EventArchiveRequested extends EventsEvent {
  final String id;
  const EventArchiveRequested(this.id);

  @override
  List<Object?> get props => [id];
}
