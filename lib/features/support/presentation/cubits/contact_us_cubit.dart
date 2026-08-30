import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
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
  }) {
    return ContactUsState(
      status: status ?? this.status,
      channels: channels ?? this.channels,
      workingHours: workingHours ?? this.workingHours,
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

  Future<void> load() async {
    emit(state.copyWith(status: ContactUsStatus.loading, clearFailure: true));
    final result = await _getContactSettingsUseCase();
    result.fold(
      onFailure: (failure) => emit(state.copyWith(
        status: ContactUsStatus.error,
        failure: failure,
      )),
      onSuccess: (settings) => emit(state.copyWith(
        status: ContactUsStatus.loaded,
        channels: _mapChannels(settings),
        workingHours: settings.workingHours,
      )),
    );
  }

  List<ContactChannel> _mapChannels(ContactSettingsEntity settings) {
    return [
      if (settings.phone != null && settings.phone!.isNotEmpty)
        ContactChannel(
          titleKey: 'contact_call_us',
          subtitleKey: settings.phone!,
          iconAsset: AssetsManager.phoneIcon,
        ),
      ContactChannel(
        titleKey: 'contact_whatsapp',
        subtitleKey: (settings.whatsapp != null && settings.whatsapp!.isNotEmpty)
            ? settings.whatsapp!
            : 'contact_whatsapp_subtitle',
        iconAsset: AssetsManager.whatsappIcon,
      ),
      if (settings.email != null && settings.email!.isNotEmpty)
        ContactChannel(
          titleKey: 'contact_email',
          subtitleKey: settings.email!,
          iconAsset: AssetsManager.contactMailIcon,
        ),
      if (settings.instagram != null && settings.instagram!.isNotEmpty)
        ContactChannel(
          titleKey: 'contact_instagram',
          subtitleKey: settings.instagram!,
          iconAsset: AssetsManager.instagramIcon,
        ),
    ];
  }
}
