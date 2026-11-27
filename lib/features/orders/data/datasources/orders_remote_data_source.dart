import 'package:dio/dio.dart';
import 'package:elite_academy/features/orders/data/models/order_model.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';

abstract class OrdersRemoteDataSource {
  Future<List<OrderModel>> getOrders({String? status, String? type});

  Future<OrderModel> getOrderById(String id);

  Future<OrderModel> createOrder({
    required String type,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? couponCode,
    OrderCreateFile? attachment,
    List<OrderCreateFile> extraAttachments = const [],
  });

  Future<OrderModel> acceptQuote(String id);

  Future<OrderModel> rejectQuote(String id, {String? reason});

  Future<OrderModel> uploadPaymentReceipt({
    required String id,
    required FormData formData,
  });

  Future<void> createFreeEditRequest({
    required String id,
    required String description,
  });

  Future<OrderModel> cancelOrder(String id, {String? reason});
}
