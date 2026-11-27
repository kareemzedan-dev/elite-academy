import 'package:dio/dio.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl({required OrdersRemoteDataSource remote})
      : _remote = remote;

  final OrdersRemoteDataSource _remote;

  @override
  Future<Result<List<OrderItem>>> getOrders({
    String? status,
    String? type,
  }) async {
    try {
      return Success(await _remote.getOrders(status: status, type: type));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrderItem>> getOrderById(String id) async {
    try {
      return Success(await _remote.getOrderById(id));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrderItem>> createOrder({
    required String type,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? couponCode,
    OrderCreateFile? attachment,
    List<OrderCreateFile> extraAttachments = const [],
  }) async {
    try {
      return Success(
        await _remote.createOrder(
          type: type,
          courseId: courseId,
          serviceId: serviceId,
          requestFields: requestFields,
          couponCode: couponCode,
          attachment: attachment,
          extraAttachments: extraAttachments,
        ),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrderItem>> acceptQuote(String id) async {
    try {
      return Success(await _remote.acceptQuote(id));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrderItem>> rejectQuote(String id, {String? reason}) async {
    try {
      return Success(await _remote.rejectQuote(id, reason: reason));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrderItem>> uploadPaymentReceipt({
    required String id,
    required FormData formData,
  }) async {
    try {
      return Success(
        await _remote.uploadPaymentReceipt(id: id, formData: formData),
      );
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> createFreeEditRequest({
    required String id,
    required String description,
  }) async {
    try {
      await _remote.createFreeEditRequest(id: id, description: description);
      return const Success(null);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<OrderItem>> cancelOrder(String id, {String? reason}) async {
    try {
      return Success(await _remote.cancelOrder(id, reason: reason));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
