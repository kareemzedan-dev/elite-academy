import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

abstract class ServicesRepository {
  Future<Result<List<ServiceItem>>> getServices({String? categoryId});

  Future<Result<ServiceItem>> getServiceById(String id);
}
