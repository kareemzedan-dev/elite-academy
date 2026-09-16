import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/cubits/upload_receipt_cubit.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/upload_order_payment_receipt_usecase.dart';

class _FakeOrdersRepository implements OrdersRepository {
  int createCount = 0;
  int uploadCount = 0;
  bool failNextUpload = true;

  @override
  Future<Result<OrderItem>> createOrder({
    required String type,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? couponCode,
    OrderCreateFile? attachment,
  }) async {
    createCount++;
    return Success(
      OrderItem(
        id: 'order-1',
        kind: OrderKind.course,
        status: OrderStatus.underReview,
        titleKey: 'Course',
        imageAsset: '',
        date: '',
      ),
    );
  }

  @override
  Future<Result<OrderItem>> uploadPaymentReceipt({
    required String id,
    required FormData formData,
  }) async {
    uploadCount++;
    if (failNextUpload) {
      failNextUpload = false;
      return const Err(NetworkFailure());
    }
    return Success(
      OrderItem(
        id: id,
        kind: OrderKind.course,
        status: OrderStatus.underReview,
        titleKey: 'Course',
        imageAsset: '',
        date: '',
      ),
    );
  }

  @override
  Future<Result<OrderItem>> acceptQuote(String id) {
    throw UnimplementedError();
  }

  @override
  Future<Result<OrderItem>> cancelOrder(String id, {String? reason}) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> createFreeEditRequest({
    required String id,
    required String description,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Result<OrderItem>> getOrderById(String id) {
    throw UnimplementedError();
  }

  @override
  Future<Result<List<OrderItem>>> getOrders({String? status, String? type}) {
    throw UnimplementedError();
  }

  @override
  Future<Result<OrderItem>> rejectQuote(String id, {String? reason}) {
    throw UnimplementedError();
  }
}

void main() {
  test('receipt retry after upload failure reuses the same order id', () async {
    final repo = _FakeOrdersRepository();
    final cubit = UploadReceiptCubit(
      createOrderUseCase: CreateOrderUseCase(repo),
      uploadOrderPaymentReceiptUseCase:
          UploadOrderPaymentReceiptUseCase(repo),
      draft: OrderSummaryData(
        titleKey: 'Course',
        imageAsset: '',
        price: '10',
        rating: 0,
        maxRating: 5,
        lecturesCount: 0,
        hoursCount: 0,
        payment: OrderSummaryData.pendingPayment,
        courseId: 'course-1',
      ),
      paymentMethod: PaymentMethod.bank,
    );

    final file = File('${Directory.systemTemp.path}/elite_receipt_test.png');
    await file.writeAsBytes(const [1, 2, 3, 4]);
    cubit.attachReceipt(XFile(file.path));

    final first = await cubit.submit();
    expect(first, isFalse);
    expect(repo.createCount, 1);
    expect(cubit.state.createdOrderId, 'order-1');

    final second = await cubit.submit();
    expect(second, isTrue);
    expect(repo.createCount, 1);
    expect(repo.uploadCount, 2);
  });
}
