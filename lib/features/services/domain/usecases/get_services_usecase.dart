import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/repositories/services_repository.dart';

class GetServicesUseCase {
  GetServicesUseCase(this._repository);

  final ServicesRepository _repository;

  Future<Result<List<ServiceItem>>> call({String? categoryId}) {
    return _repository.getServices(categoryId: categoryId);
  }
}
