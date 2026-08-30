import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/support/domain/entities/faq_entity.dart';
import 'package:elite_academy/features/support/domain/repositories/support_repository.dart';

class GetFaqsUseCase {
  GetFaqsUseCase(this._repository);
  final SupportRepository _repository;

  Future<Result<List<FaqEntity>>> call() {
    return _repository.getFaqs();
  }
}
