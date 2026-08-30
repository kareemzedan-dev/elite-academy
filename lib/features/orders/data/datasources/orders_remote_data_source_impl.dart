import 'package:dio/dio.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:elite_academy/features/orders/data/models/order_model.dart';

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  OrdersRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<OrderModel>> getOrders({String? status, String? type}) async {
    final response = await _client.get(
      ApiConstants.studentOrders,
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );
    final items = ApiClient.dataAsItems(response);
    return items
        .whereType<Map>()
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    final response = await _client.get(ApiConstants.studentOrderById(id));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return OrderModel.fromJson(data);
  }

  @override
  Future<OrderModel> createOrder({
    required String type,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? couponCode,
  }) async {
    // ignore: avoid_print
    print(
      '[OrderFlow] Creating order → POST '
      'type=$type courseId=$courseId serviceId=$serviceId '
      'coupon=$couponCode fields=$requestFields',
    );
    final response = await _client.post(
      ApiConstants.studentOrders,
      data: {
        'type': type,
        if (courseId != null) 'courseId': courseId,
        if (serviceId != null) 'serviceId': serviceId,
        if (requestFields != null) 'requestFields': requestFields,
        if (couponCode != null && couponCode.isNotEmpty) 'couponCode': couponCode,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final order = OrderModel.fromJson(data);
    // ignore: avoid_print
    print('[OrderFlow] Order created successfully id=${order.id}');
    return order;
  }

  @override
  Future<OrderModel> acceptQuote(String id) async {
    final response =
        await _client.post(ApiConstants.studentOrderAcceptQuote(id));
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return OrderModel.fromJson(data);
  }

  @override
  Future<OrderModel> rejectQuote(String id, {String? reason}) async {
    final response = await _client.post(
      ApiConstants.studentOrderRejectQuote(id),
      data: {if (reason != null) 'reason': reason},
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return OrderModel.fromJson(data);
  }

  @override
  Future<OrderModel> uploadPaymentReceipt({
    required String id,
    required FormData formData,
  }) async {
    final response = await _client.postMultipart(
      ApiConstants.studentOrderPaymentReceipt(id),
      formData: formData,
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return OrderModel.fromJson(data);
  }

  @override
  Future<void> createFreeEditRequest({
    required String id,
    required String description,
  }) async {
    await _client.post(
      ApiConstants.studentOrderFreeEditRequests(id),
      data: {'description': description},
    );
  }

  @override
  Future<OrderModel> cancelOrder(String id, {String? reason}) async {
    final response = await _client.post(
      ApiConstants.studentOrderCancel(id),
      data: {if (reason != null) 'reason': reason},
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    return OrderModel.fromJson(data);
  }
}
