import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/trip_point.dart';
import '../../domain/entities/vehicle_location.dart';
import '../../domain/usecases/get_trip_history.dart';
import '../../domain/usecases/get_vehicle_locations.dart';

part 'map_event.dart';
part 'map_state.dart';

/// BLoC for managing map state with real-time vehicle locations
class MapBloc extends Bloc<MapEvent, MapState> {
  final GetVehicleLocations getVehicleLocations;
  final WatchVehicleLocations watchVehicleLocations;
  final GetTripHistory getTripHistory;
  final GetDayTripPoints getDayTripPoints;

  StreamSubscription? _locationsSubscription;
  Timer? _playbackTimer;
  int _tripRequest = 0;

  MapBloc({
    required this.getVehicleLocations,
    required this.watchVehicleLocations,
    required this.getTripHistory,
    required this.getDayTripPoints,
  }) : super(const MapState()) {
    on<StartWatchingLocations>(_onStartWatchingLocations);
    on<StopWatchingLocations>(_onStopWatchingLocations);
    on<LocationsUpdated>(_onLocationsUpdated);
    on<LocationsError>(_onLocationsError);
    on<SelectVehicle>(_onSelectVehicle);
    on<ClearVehicleSelection>(_onClearVehicleSelection);
    on<LoadTripHistory>(_onLoadTripHistory);
    on<ClearTripHistory>(_onClearTripHistory);
    on<StartTripPlayback>(_onStartTripPlayback);
    on<PauseTripPlayback>(_onPauseTripPlayback);
    on<StopTripPlayback>(_onStopTripPlayback);
    on<UpdatePlaybackPosition>(_onUpdatePlaybackPosition);
    on<ChangePlaybackSpeed>(_onChangePlaybackSpeed);
    on<ClearMapError>(_onClearMapError);
    on<ToggleTrafficLayer>(_onToggleTrafficLayer);
    on<ChangeMapType>(_onChangeMapType);
  }

  Future<void> _onStartWatchingLocations(
    StartWatchingLocations event,
    Emitter<MapState> emit,
  ) async {
    emit(state.copyWith(status: MapStatus.loading));

    await _locationsSubscription?.cancel();

    _locationsSubscription = watchVehicleLocations(NoParams()).listen(
      (either) {
        either.fold(
          (failure) => add(LocationsError(failure.message)),
          (locations) => add(LocationsUpdated(locations)),
        );
      },
      onError: (error) {
        add(LocationsError(error.toString()));
      },
    );
  }

  Future<void> _onStopWatchingLocations(
    StopWatchingLocations event,
    Emitter<MapState> emit,
  ) async {
    await _locationsSubscription?.cancel();
    _locationsSubscription = null;
  }

  void _onLocationsUpdated(LocationsUpdated event, Emitter<MapState> emit) {
    final selected = state.selectedVehicle;
    final updated = selected == null
        ? null
        : event.locations
              .where(
                (location) =>
                    location.vehicleId == selected.vehicleId &&
                    location.trackerId == selected.trackerId,
              )
              .firstOrNull;
    if (selected != null && updated == null) {
      _onClearVehicleSelection(const ClearVehicleSelection(), emit);
    }
    emit(
      state.copyWith(
        status: MapStatus.loaded,
        vehicleLocations: event.locations,
        selectedVehicle: updated,
        errorMessage: null,
      ),
    );
  }

  void _onLocationsError(LocationsError event, Emitter<MapState> emit) {
    _onClearVehicleSelection(const ClearVehicleSelection(), emit);
    emit(
      state.copyWith(
        status: MapStatus.error,
        vehicleLocations: const [],
        errorMessage: event.message,
      ),
    );
  }

  void _onSelectVehicle(SelectVehicle event, Emitter<MapState> emit) {
    ++_tripRequest;
    _stopPlaybackTimer();
    emit(
      state.copyWith(
        selectedVehicle: event.vehicle,
        // Clear any trip data when selecting a new vehicle
        clearTripHistory: true,
        tripPoints: const [],
        playbackStatus: PlaybackStatus.idle,
        playbackPosition: 0,
      ),
    );
  }

  void _onClearVehicleSelection(
    ClearVehicleSelection event,
    Emitter<MapState> emit,
  ) {
    ++_tripRequest;
    _stopPlaybackTimer();
    emit(
      state.copyWith(
        clearSelectedVehicle: true,
        clearTripHistory: true,
        tripPoints: const [],
        playbackStatus: PlaybackStatus.idle,
        playbackPosition: 0,
      ),
    );
  }

  Future<void> _onLoadTripHistory(
    LoadTripHistory event,
    Emitter<MapState> emit,
  ) async {
    if (state.selectedVehicle == null) return;

    _stopPlaybackTimer();
    final request = ++_tripRequest;
    final vehicleId = state.selectedVehicle!.vehicleId;
    emit(state.copyWith(tripStatus: TripStatus.loading));

    final result = await getTripHistory(
      TripHistoryParams(
        vehicleId: vehicleId,
        startDate: event.startDate,
        endDate: event.endDate,
      ),
    );

    if (request != _tripRequest) return;
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            tripStatus: TripStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (trip) {
        emit(
          state.copyWith(
            tripStatus: TripStatus.loaded,
            tripHistory: trip,
            tripPoints: trip.points,
            playbackPosition: 0,
          ),
        );
      },
    );
  }

  void _onClearTripHistory(ClearTripHistory event, Emitter<MapState> emit) {
    ++_tripRequest;
    _stopPlaybackTimer();
    emit(
      state.copyWith(
        clearTripHistory: true,
        tripPoints: const [],
        tripStatus: TripStatus.initial,
        playbackStatus: PlaybackStatus.idle,
        playbackPosition: 0,
      ),
    );
  }

  void _onStartTripPlayback(StartTripPlayback event, Emitter<MapState> emit) {
    if (state.tripPoints.isEmpty) return;

    final position = state.playbackPosition >= state.tripPoints.length - 1
        ? 0
        : state.playbackPosition;
    emit(
      state.copyWith(
        playbackStatus: PlaybackStatus.playing,
        playbackPosition: position,
      ),
    );
    _startPlaybackTimer();
  }

  void _onPauseTripPlayback(PauseTripPlayback event, Emitter<MapState> emit) {
    _stopPlaybackTimer();
    emit(state.copyWith(playbackStatus: PlaybackStatus.paused));
  }

  void _onStopTripPlayback(StopTripPlayback event, Emitter<MapState> emit) {
    _stopPlaybackTimer();
    emit(
      state.copyWith(playbackStatus: PlaybackStatus.idle, playbackPosition: 0),
    );
  }

  void _onUpdatePlaybackPosition(
    UpdatePlaybackPosition event,
    Emitter<MapState> emit,
  ) {
    final maxPosition = state.tripPoints.length - 1;
    final newPosition = event.position.clamp(0, maxPosition);

    // Auto-stop when reaching the end
    final playbackStatus = newPosition >= maxPosition
        ? PlaybackStatus.idle
        : state.playbackStatus;

    if (playbackStatus == PlaybackStatus.idle) {
      _stopPlaybackTimer();
    }

    emit(
      state.copyWith(
        playbackPosition: newPosition,
        playbackStatus: playbackStatus,
      ),
    );
  }

  void _onChangePlaybackSpeed(
    ChangePlaybackSpeed event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(playbackSpeed: event.speed));
    if (state.isPlaying) {
      _startPlaybackTimer();
    }
  }

  void _startPlaybackTimer() {
    _stopPlaybackTimer();
    final interval = Duration(
      milliseconds: (500 / state.playbackSpeed).round(),
    );
    _playbackTimer = Timer.periodic(interval, (_) {
      if (state.isPlaying) {
        add(UpdatePlaybackPosition(state.playbackPosition + 1));
      }
    });
  }

  void _stopPlaybackTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
  }

  void _onClearMapError(ClearMapError event, Emitter<MapState> emit) {
    emit(
      state.copyWith(
        status: state.vehicleLocations.isEmpty
            ? MapStatus.initial
            : MapStatus.loaded,
        errorMessage: null,
      ),
    );
  }

  void _onToggleTrafficLayer(ToggleTrafficLayer event, Emitter<MapState> emit) {
    emit(state.copyWith(showTraffic: !state.showTraffic));
  }

  void _onChangeMapType(ChangeMapType event, Emitter<MapState> emit) {
    emit(state.copyWith(mapType: event.mapType));
  }

  @override
  Future<void> close() {
    _locationsSubscription?.cancel();
    _stopPlaybackTimer();
    return super.close();
  }
}
