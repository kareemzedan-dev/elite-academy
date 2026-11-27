import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';

abstract class OrdersRepository {
  Future<Result<List<OrderItem>>> getOrders({String? status, String? type});

  Future<Result<OrderItem>> getOrderById(String id);

  Future<Result<OrderItem>> createOrder({
    required String type,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? couponCode,
    OrderCreateFile? attachment,
    List<OrderCreateFile> extraAttachments = const [],
  });

  Future<Result<OrderItem>> acceptQuote(String id);

  Future<Result<OrderItem>> rejectQuote(String id, {String? reason});

  Future<Result<OrderItem>> uploadPaymentReceipt({
    required String id,
    required FormData formData,
  });

  Future<Result<void>> createFreeEditRequest({
    required String id,
    required String description,
  });

  Future<Result<OrderItem>> cancelOrder(String id, {String? reason});
}
