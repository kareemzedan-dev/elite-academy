import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class UploadOrderPaymentReceiptUseCase {
  UploadOrderPaymentReceiptUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<OrderItem>> call({
    required String id,
    required FormData formData,
  }) {
    return _repository.uploadPaymentReceipt(id: id, formData: formData);
  }
}
