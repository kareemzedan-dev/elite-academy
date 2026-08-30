import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/services/data/datasources/services_remote_data_source.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/repositories/services_repository.dart';

class ServicesRepositoryImpl implements ServicesRepository {
  ServicesRepositoryImpl({required ServicesRemoteDataSource remote})
      : _remote = remote;

  final ServicesRemoteDataSource _remote;

  @override
  Future<Result<List<ServiceItem>>> getServices({String? categoryId}) async {
    try {
      final all = await _remote.getServices(categoryId: categoryId);
      // Guest `/services` mixes academy marketplace rows with organization
      // catalog rows. Marketplace services have no `organizationId`;
      // organization services always include a non-empty `organizationId`.
      final marketplace =
          all.where((service) => service.isMarketplaceService).toList();

      debugPrint(
        '[ServicesDebug] repository filter by organizationId: '
        'api=${all.length} marketplace=${marketplace.length} '
        'organization=${all.length - marketplace.length}',
      );
      for (final s in marketplace) {
        debugPrint(
          '[ServicesDebug] marketplace keep id=${s.id} '
          'title="${s.titleKey}" organizationId=${s.organizationId}',
        );
      }
      for (final s in all.where((e) => !e.isMarketplaceService)) {
        debugPrint(
          '[ServicesDebug] organization skip id=${s.id} '
          'title="${s.titleKey}" organizationId=${s.organizationId}',
        );
      }

      return Success(marketplace);
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ServiceItem>> getServiceById(String id) async {
    try {
      return Success(await _remote.getServiceById(id));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
