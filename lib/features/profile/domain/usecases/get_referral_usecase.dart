import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/profile/domain/entities/referral_entity.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class GetReferralUseCase {
  GetReferralUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<ReferralEntity>> call() {
    return _repository.getReferral();
  }
}
