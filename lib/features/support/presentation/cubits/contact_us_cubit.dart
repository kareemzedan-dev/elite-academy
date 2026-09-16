import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/support/domain/entities/contact_launch_targets.dart';
import 'package:elite_academy/features/support/domain/entities/contact_settings_entity.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';
import 'package:elite_academy/features/support/domain/usecases/get_contact_settings_usecase.dart';

enum ContactUsStatus { initial, loading, loaded, error }

class ContactUsState extends Equatable {
  const ContactUsState({
    this.status = ContactUsStatus.initial,
    this.channels = const [],
    this.workingHours,
    this.failure,
  });

  final ContactUsStatus status;
  final List<ContactChannel> channels;
  final String? workingHours;
  final Failure? failure;

  bool get isLoading => status == ContactUsStatus.loading;
  bool get hasError => status == ContactUsStatus.error;

  ContactUsState copyWith({
    ContactUsStatus? status,
    List<ContactChannel>? channels,
    String? workingHours,
    Failure? failure,
    bool clearFailure = false,
    bool clearWorkingHours = false,
  }) {
    return ContactUsState(
      status: status ?? this.status,
      channels: channels ?? this.channels,
      workingHours: clearWorkingHours
          ? null
          : (workingHours ?? this.workingHours),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, channels, workingHours, failure];
}

class ContactUsCubit extends Cubit<ContactUsState> {
  ContactUsCubit({required GetContactSettingsUseCase getContactSettingsUseCase})
    : _getContactSettingsUseCase = getContactSettingsUseCase,
      super(const ContactUsState());

  final GetContactSettingsUseCase _getContactSettingsUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: ContactUsStatus.loading, clearFailure: true));
    await _fetchContact(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'ContactUs',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchContact(silent: true),
    );
  }

  Future<bool> _fetchContact({required bool silent}) async {
    final result = await _getContactSettingsUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][ContactUs] failed: $failure');
          return false;
        }
        emit(state.copyWith(status: ContactUsStatus.error, failure: failure));
        return false;
      },
      onSuccess: (settings) {
        emit(
          state.copyWith(
            status: ContactUsStatus.loaded,
            channels: mapChannels(settings),
            workingHours: settings.workingHours,
            clearWorkingHours: settings.workingHours == null,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  @visibleForTesting
  static List<ContactChannel> mapChannels(ContactSettingsEntity settings) {
    return [
      if (ContactLaunchTargets.tel(settings.phone) != null)
        ContactChannel(
          titleKey: 'contact_call_us',
          subtitleKey: settings.phone!,
          iconAsset: AssetsManager.phoneIcon,
          uri: ContactLaunchTargets.tel(settings.phone),
        ),
      if (ContactLaunchTargets.whatsapp(settings.whatsapp) != null)
        ContactChannel(
          titleKey: 'contact_whatsapp',
          subtitleKey: settings.whatsapp!,
          iconAsset: AssetsManager.whatsappIcon,
          uri: ContactLaunchTargets.whatsapp(settings.whatsapp),
        ),
      if (ContactLaunchTargets.email(settings.email) != null)
        ContactChannel(
          titleKey: 'contact_email',
          subtitleKey: settings.email!,
          iconAsset: AssetsManager.contactMailIcon,
          uri: ContactLaunchTargets.email(settings.email),
        ),
      if (ContactLaunchTargets.web(settings.instagram) != null)
        ContactChannel(
          titleKey: 'contact_instagram',
          subtitleKey: settings.instagram!,
          iconAsset: AssetsManager.instagramIcon,
          uri: ContactLaunchTargets.web(settings.instagram),
        ),
    ];
  }
}
