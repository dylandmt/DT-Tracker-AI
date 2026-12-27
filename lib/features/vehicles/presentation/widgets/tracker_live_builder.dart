import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../map/domain/entities/vehicle_location.dart';
import '../../../map/domain/usecases/get_vehicle_location.dart';

/// Shares one live subscription and one clock across the two tracker cards.
class TrackerLiveBuilder extends StatefulWidget {
  const TrackerLiveBuilder({
    super.key,
    required this.vehicleId,
    required this.trackerId,
    required this.watch,
    required this.builder,
    this.now = DateTime.now,
  });

  final String vehicleId;
  final String? trackerId;
  final WatchVehicleLocation watch;
  final DateTime Function() now;
  final Widget Function(
    VehicleLocationEntity? location,
    TrackerConnection? connection,
  )
  builder;

  @override
  State<TrackerLiveBuilder> createState() => _TrackerLiveBuilderState();
}

class _TrackerLiveBuilderState extends State<TrackerLiveBuilder>
    with WidgetsBindingObserver {
  StreamSubscription<VehicleLocationEntity?>? _subscription;
  Timer? _timer;
  VehicleLocationEntity? _location;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscribe();
  }

  @override
  void didUpdateWidget(TrackerLiveBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicleId != widget.vehicleId ||
        oldWidget.trackerId != widget.trackerId ||
        oldWidget.watch != widget.watch) {
      _subscribe();
    }
  }

  void _subscribe() {
    _subscription?.cancel();
    _timer?.cancel();
    _location = null;
    if (widget.trackerId == null) return;
    _subscription = widget
        .watch(IdParams(id: widget.vehicleId))
        .map(
          (result) => result.fold<VehicleLocationEntity?>(
            (_) => null,
            (location) => location,
          ),
        )
        .listen(_update, onError: (Object _) => _update(null));
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _tick());
  }

  void _update(VehicleLocationEntity? value) {
    setState(() {
      _location =
          value?.vehicleId == widget.vehicleId &&
              value?.trackerId == widget.trackerId
          ? value
          : null;
    });
  }

  void _tick() {
    if (_location != null) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_location, _location?.connectionAt(widget.now()));
}
