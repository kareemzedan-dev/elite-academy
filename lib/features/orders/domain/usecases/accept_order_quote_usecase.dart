import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class AcceptOrderQuoteUseCase {
  AcceptOrderQuoteUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<OrderItem>> call(String id) => _repository.acceptQuote(id);
}
