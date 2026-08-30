import 'package:equatable/equatable.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';

enum ProfileStatus { initial, loading, loaded, error }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.language = AppLanguage.arabic,
    this.orderNotifications = true,
    this.offersNotifications = false,
    this.failure,
    this.isTogglingNotifications = false,
  });

  final ProfileStatus status;
  final UserEntity? user;
  final AppLanguage language;
  final bool orderNotifications;
  final bool offersNotifications;
  final Failure? failure;
  final bool isTogglingNotifications;

  bool get isArabic => language == AppLanguage.arabic;
  bool get isLoading => status == ProfileStatus.loading;
  bool get hasError => status == ProfileStatus.error;

  ProfileState copyWith({
    ProfileStatus? status,
    UserEntity? user,
    AppLanguage? language,
    bool? orderNotifications,
    bool? offersNotifications,
    Failure? failure,
    bool clearFailure = false,
    bool? isTogglingNotifications,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      language: language ?? this.language,
      orderNotifications: orderNotifications ?? this.orderNotifications,
      offersNotifications: offersNotifications ?? this.offersNotifications,
      failure: clearFailure ? null : (failure ?? this.failure),
      isTogglingNotifications:
          isTogglingNotifications ?? this.isTogglingNotifications,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        language,
        orderNotifications,
        offersNotifications,
        failure,
        isTogglingNotifications,
      ];
}
