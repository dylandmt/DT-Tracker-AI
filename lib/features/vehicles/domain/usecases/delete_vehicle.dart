import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/vehicle_repository.dart';

class DeleteVehicleParams extends IdParams {
  const DeleteVehicleParams({required super.id, this.pin});
  final String? pin;
}

class DeleteVehicle implements UseCase<void, DeleteVehicleParams> {
  final VehicleRepository repository;

  DeleteVehicle(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteVehicleParams params) async {
    return await repository.deleteVehicle(params.id, pin: params.pin);
  }
}
