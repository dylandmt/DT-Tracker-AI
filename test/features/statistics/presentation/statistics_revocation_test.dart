import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dt_tracker_ai/core/errors/failures.dart';
import 'package:dt_tracker_ai/features/statistics/domain/entities/statistics.dart';
import 'package:dt_tracker_ai/features/statistics/domain/repositories/statistics_repository.dart';
import 'package:dt_tracker_ai/features/statistics/domain/usecases/statistics_usecases.dart';
import 'package:dt_tracker_ai/features/statistics/presentation/bloc/statistics_bloc.dart';
import 'package:dt_tracker_ai/features/vehicles/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _StatisticsRepository extends Mock implements StatisticsRepository {}

void main() {
  test(
    'ignores a late statistics response after the selection is revoked',
    () async {
      final repository = _StatisticsRepository();
      final response = Completer<Either<Failure, VehicleStatistics>>();
      final started = Completer<void>();
      final from = DateTime.utc(2026, 10, 1);
      final to = DateTime.utc(2026, 10, 2);
      final vehicle = VehicleEntity(
        id: 'vehicle',
        name: 'Vehicle',
        plateNumber: 'DEV',
        trackerId: 'tracker',
        createdAt: from,
        updatedAt: from,
      );
      when(
        () =>
            repository.getStatistics(vehicleId: vehicle.id, from: from, to: to),
      ).thenAnswer((_) {
        started.complete();
        return response.future;
      });
      final bloc = StatisticsBloc(
        getStatistics: GetVehicleStatistics(repository),
      );
      bloc.add(StatisticsRequested(vehicle: vehicle, from: from, to: to));
      await started.future;

      final revoked = bloc.stream.firstWhere(
        (state) => state.status == StatisticsStatus.empty,
      );
      bloc.add(StatisticsRequested(vehicle: null, from: from, to: to));
      await revoked;
      response.complete(
        Right(
          VehicleStatistics(
            vehicleId: vehicle.id,
            from: from,
            to: to,
            summary: const StatisticsSummary(
              distanceKm: 3,
              averageDailyDistanceKm: 3,
              averageSpeedKmh: 10,
              maxSpeedKmh: 10,
              movingMinutes: 18,
            ),
            days: const [],
          ),
        ),
      );
      await bloc.close();
      expect(bloc.state.status, StatisticsStatus.empty);
      expect(bloc.state.statistics, isNull);
      expect(bloc.state.selectedVehicle, isNull);
    },
  );
}
