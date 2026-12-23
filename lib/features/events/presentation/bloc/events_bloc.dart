import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../../vehicles/domain/usecases/watch_vehicles.dart';
import '../../domain/entities/tracker_event.dart';
import '../../domain/usecases/event_usecases.dart';

part 'events_event.dart';
part 'events_state.dart';

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  final WatchVehicles watchVehicles;
  StreamSubscription? _vehiclesSubscription;
  final WatchEvents watchEvents;
  final MarkEventAsRead markEventAsRead;
  final ArchiveEvent archiveEvent;
  StreamSubscription? _subscription;

  EventsBloc({
    required this.watchVehicles,
    required this.watchEvents,
    required this.markEventAsRead,
    required this.archiveEvent,
  }) : super(const EventsState()) {
    on<EventsSubscriptionRequested>(_subscribe);
    on<_VehiclesUpdated>(
      (event, emit) => emit(
        state.copyWith(
          vehicles: {for (final vehicle in event.vehicles) vehicle.id: vehicle},
        ),
      ),
    );
    on<EventsUpdated>(_updated);
    on<EventReadRequested>(_markRead);
    on<EventArchiveRequested>(_archive);
  }

  void _subscribe(
    EventsSubscriptionRequested event,
    Emitter<EventsState> emit,
  ) {
    _subscription?.cancel();
    _vehiclesSubscription?.cancel();
    emit(state.copyWith(isLoading: true, loadFailed: false));
    // Vehicle metadata is optional. Older events still have a snapshot name.
    _vehiclesSubscription = watchVehicles(const NoParams()).listen(
      (result) => result.fold(
        (_) => add(const _VehiclesUpdated([])),
        (vehicles) => add(_VehiclesUpdated(vehicles)),
      ),
      onError: (Object _) => add(const _VehiclesUpdated([])),
    );
    _subscription = watchEvents(const NoParams()).listen(
      (result) => result.fold(
        (failure) => add(EventsUpdated(error: failure.message)),
        (events) => add(EventsUpdated(events: events)),
      ),
      onError: (Object error) => add(EventsUpdated(error: error.toString())),
    );
  }

  void _updated(EventsUpdated event, Emitter<EventsState> emit) => emit(
    state.copyWith(
      isLoading: false,
      events: event.events?.where((item) => item.status != 'archived').toList(),
      loadFailed: event.error != null,
    ),
  );

  Future<void> _markRead(
    EventReadRequested event,
    Emitter<EventsState> emit,
  ) async {
    if (state.updateFailed) emit(state.copyWith());
    final result = await markEventAsRead(event.ids);
    result.fold((_) => emit(state.copyWith(updateFailed: true)), (_) {});
  }

  Future<void> _archive(
    EventArchiveRequested event,
    Emitter<EventsState> emit,
  ) async {
    if (state.updateFailed) emit(state.copyWith());
    final result = await archiveEvent(IdParams(id: event.id));
    result.fold((_) => emit(state.copyWith(updateFailed: true)), (_) {});
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _vehiclesSubscription?.cancel();
    return super.close();
  }
}
