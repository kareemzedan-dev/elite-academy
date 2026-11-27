import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class CreateOrderUseCase {
  CreateOrderUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<OrderItem>> call({
    required String type,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? couponCode,
    OrderCreateFile? attachment,
    List<OrderCreateFile> extraAttachments = const [],
  }) {
    return _repository.createOrder(
      type: type,
      courseId: courseId,
      serviceId: serviceId,
      requestFields: requestFields,
      couponCode: couponCode,
      attachment: attachment,
      extraAttachments: extraAttachments,
    );
  }
}
