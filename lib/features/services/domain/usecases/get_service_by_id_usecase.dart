import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/repositories/services_repository.dart';

class GetServiceByIdUseCase {
  GetServiceByIdUseCase(this._repository);

  final ServicesRepository _repository;

  Future<Result<ServiceItem>> call(String id) {
    return _repository.getServiceById(id);
  }
}
