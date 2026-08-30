import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/features/support/data/datasources/support_remote_data_source.dart';
import 'package:elite_academy/features/support/domain/entities/contact_settings_entity.dart';
import 'package:elite_academy/features/support/domain/entities/faq_entity.dart';
import 'package:elite_academy/features/support/domain/entities/payment_settings_entity.dart';
import 'package:elite_academy/features/support/domain/entities/static_page_entity.dart';
import 'package:elite_academy/features/support/domain/repositories/support_repository.dart';

class SupportRepositoryImpl implements SupportRepository {
  SupportRepositoryImpl({required SupportRemoteDataSource remote})
      : _remote = remote;

  final SupportRemoteDataSource _remote;

  @override
  Future<Result<List<FaqEntity>>> getFaqs() async {
    try {
      return Success(await _remote.getFaqs());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<StaticPageEntity>> getStaticPage(String slug) async {
    try {
      return Success(await _remote.getStaticPage(slug));
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<ContactSettingsEntity>> getContactSettings() async {
    try {
      return Success(await _remote.getContactSettings());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<PaymentSettingsEntity>> getPaymentSettings() async {
    try {
      return Success(await _remote.getPaymentSettings());
    } on ApiException catch (e) {
      return Err(e.failure);
    } catch (e) {
      return Err(UnknownFailure(message: e.toString()));
    }
  }
}
