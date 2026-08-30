import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class GetOrdersUseCase {
  GetOrdersUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<List<OrderItem>>> call({String? status, String? type}) {
    return _repository.getOrders(status: status, type: type);
  }
}
