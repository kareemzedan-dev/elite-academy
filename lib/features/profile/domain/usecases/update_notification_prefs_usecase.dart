import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';

class UpdateNotificationPrefsUseCase {
  UpdateNotificationPrefsUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<void>> call({
    bool? notifyOrderUpdates,
    bool? notifyPromotions,
  }) {
    return _repository.updateNotificationPrefs(
      notifyOrderUpdates: notifyOrderUpdates,
      notifyPromotions: notifyPromotions,
    );
  }
}
