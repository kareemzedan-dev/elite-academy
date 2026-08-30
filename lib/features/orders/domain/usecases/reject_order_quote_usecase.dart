import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class RejectOrderQuoteUseCase {
  RejectOrderQuoteUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<OrderItem>> call(String id, {String? reason}) {
    return _repository.rejectQuote(id, reason: reason);
  }
}
