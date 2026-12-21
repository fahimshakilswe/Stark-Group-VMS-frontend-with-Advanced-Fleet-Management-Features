import 'package:stark_vms_frontend/features/vehicles/domain/entities/vehicle_entity.dart';
import 'package:stark_vms_frontend/features/vehicles/domain/repositories/vehicle_repository.dart';

class UpdateVehicleStatusUseCase {
  final VehicleRepository _repository;

  UpdateVehicleStatusUseCase(this._repository);

  Future<VehicleEntity> call({required int id, required String status}) {
    return _repository.updateVehicleStatus(id, status);
  }
}
