import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:elite_academy/features/orders/data/models/order_model.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';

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
    OrderCreateFile? attachment,
    List<OrderCreateFile> extraAttachments = const [],
  }) async {
    final files = [
      if (attachment != null) attachment,
      ...extraAttachments,
    ];
    // POST /student/orders is a JSON contract (`type`, `serviceId`,
    // `requestFields`). Multipart leaves `req.body` empty, so Joi returns
    // `"type" is required`. File fields travel as filenames in requestFields.
    debugPrint(
      '[OrderFlow] Creating order → POST '
      'type=$type courseId=$courseId serviceId=$serviceId '
      'coupon=$couponCode hasFile=${files.isNotEmpty} fileCount=${files.length}',
    );
    debugPrint(
      '[OrderFlowDebug] POST json type=$type serviceId=$serviceId '
      'requestFieldKeys=${requestFields?.keys.toList()} '
      'localFileNames=${files.map((file) => file.filename).toList()}',
    );
    final fields = Map<String, dynamic>.from(requestFields ?? const {});
    for (final file in files) {
      final uploaded = await _uploadRequestFile(file);
      final key = file.fieldKey;
      if (key.isNotEmpty && key != 'file') {
        fields[key] = uploaded;
      } else {
        fields.putIfAbsent('file', () => uploaded);
      }
    }
    final response = await _client.post(
      ApiConstants.studentOrders,
      data: {
        'type': type,
        if (courseId != null) 'courseId': courseId,
        if (serviceId != null) 'serviceId': serviceId,
        if (fields.isNotEmpty) 'requestFields': fields,
        if (couponCode != null && couponCode.isNotEmpty) 'couponCode': couponCode,
      },
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final order = OrderModel.fromJson(data);
    debugPrint('[OrderFlow] Order created successfully id=${order.id}');
    return order;
  }

  Future<String> _uploadRequestFile(OrderCreateFile file) async {
    debugPrint(
      '[OrderFlowDebug] uploading request file key=${file.fieldKey} '
      'name=${file.filename}',
    );
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.filename),
    });
    final response = await _client.postMultipart(
      ApiConstants.studentOrderRequestFile,
      formData: formData,
    );
    final data = ApiClient.dataAsMap(response) ?? const <String, dynamic>{};
    final url = data['fileUrl'] as String? ?? data['url'] as String?;
    if (url == null || url.isEmpty) {
      throw StateError('Request file upload did not return fileUrl');
    }
    return url;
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
    final nested = data['order'];
    final json = nested is Map
        ? Map<String, dynamic>.from(nested)
        : data;
    return OrderModel.fromJson(json);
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
