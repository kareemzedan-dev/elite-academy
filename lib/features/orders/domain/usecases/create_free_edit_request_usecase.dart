import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class CreateFreeEditRequestUseCase {
  CreateFreeEditRequestUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<void>> call({
    required String orderId,
    required String description,
  }) {
    return _repository.createFreeEditRequest(
      id: orderId,
      description: description,
    );
  }
}
