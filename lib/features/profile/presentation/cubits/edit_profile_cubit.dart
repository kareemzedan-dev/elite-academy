import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/domain/validators/auth_validators.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/upload_avatar_usecase.dart';

class EditProfileState extends Equatable {
  const EditProfileState({
    this.isSaving = false,
    this.isUploadingAvatar = false,
    this.isPickingAvatar = false,
    this.localAvatarPath,
    this.failure,
    this.pickErrorKey,
  });

  final bool isSaving;
  final bool isUploadingAvatar;
  final bool isPickingAvatar;
  final String? localAvatarPath;
  final Failure? failure;
  final String? pickErrorKey;

  EditProfileState copyWith({
    bool? isSaving,
    bool? isUploadingAvatar,
    bool? isPickingAvatar,
    String? localAvatarPath,
    Failure? failure,
    String? pickErrorKey,
    bool clearLocalAvatar = false,
    bool clearFailure = false,
    bool clearPickError = false,
  }) {
    return EditProfileState(
      isSaving: isSaving ?? this.isSaving,
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
      isPickingAvatar: isPickingAvatar ?? this.isPickingAvatar,
      localAvatarPath:
          clearLocalAvatar ? null : (localAvatarPath ?? this.localAvatarPath),
      failure: clearFailure ? null : (failure ?? this.failure),
      pickErrorKey: clearPickError ? null : (pickErrorKey ?? this.pickErrorKey),
    );
  }

  @override
  List<Object?> get props => [
        isSaving,
        isUploadingAvatar,
        isPickingAvatar,
        localAvatarPath,
        failure,
        pickErrorKey,
      ];
}

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit({
    required UpdateProfileUseCase updateProfileUseCase,
    required UploadAvatarUseCase uploadAvatarUseCase,
    required SessionCubit sessionCubit,
    required UserEntity user,
    ImagePicker? picker,
  })  : _updateProfileUseCase = updateProfileUseCase,
        _uploadAvatarUseCase = uploadAvatarUseCase,
        _sessionCubit = sessionCubit,
        _picker = picker ?? ImagePicker(),
        _user = user,
        super(const EditProfileState()) {
    nameController = TextEditingController(text: user.fullName);
    emailController = TextEditingController(text: user.email);
    phoneController = TextEditingController(text: user.phoneNumber ?? '');
    universityController = TextEditingController(text: user.university ?? '');
    specializationController = TextEditingController(text: user.major ?? '');
    phoneCountryCode = user.phoneCountryCode ?? '+962';
  }

  final UpdateProfileUseCase _updateProfileUseCase;
  final UploadAvatarUseCase _uploadAvatarUseCase;
  final SessionCubit _sessionCubit;
  final ImagePicker _picker;
  UserEntity _user;
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController universityController;
  late final TextEditingController specializationController;
  late String phoneCountryCode;

  UserEntity get user => _user;
  String? get avatarUrl => _user.avatarUrl;

  String? validateName(String? value) => AuthValidators.fullName(value);
  String? validateEmail(String? value) => AuthValidators.email(value);
  String? validatePhone(String? value) => AuthValidators.phone(value);
  String? validateRequired(String? value) => AuthValidators.requiredField(value);

  Future<void> pickAndUploadAvatar() async {
    if (state.isUploadingAvatar || state.isPickingAvatar || state.isSaving) {
      return;
    }

    emit(
      state.copyWith(
        isPickingAvatar: true,
        clearPickError: true,
        clearFailure: true,
      ),
    );

    XFile? file;
    try {
      file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 2048,
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isPickingAvatar: false,
          pickErrorKey: 'upload_receipt_pick_error',
        ),
      );
      return;
    }

    if (isClosed) return;
    if (file == null) {
      emit(state.copyWith(isPickingAvatar: false));
      return;
    }

    emit(
      state.copyWith(
        isPickingAvatar: false,
        isUploadingAvatar: true,
        localAvatarPath: file.path,
        clearFailure: true,
        clearPickError: true,
      ),
    );

    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(
          file.path,
          filename: file.name,
        ),
      });

      final result = await _uploadAvatarUseCase(formData: formData);
      if (isClosed) return;

      result.fold(
        onFailure: (failure) {
          emit(
            state.copyWith(
              isUploadingAvatar: false,
              failure: failure,
              clearLocalAvatar: true,
            ),
          );
        },
        onSuccess: (updated) {
          final merged = _user.copyWith(
            id: updated.id.isNotEmpty ? updated.id : null,
            fullName:
                updated.fullName.trim().isNotEmpty ? updated.fullName : null,
            email: updated.email.trim().isNotEmpty ? updated.email : null,
            role: updated.role.isNotEmpty ? updated.role : null,
            phoneCountryCode: updated.phoneCountryCode,
            phoneNumber: updated.phoneNumber,
            avatarUrl: updated.avatarUrl ?? _user.avatarUrl,
            university: updated.university,
            major: updated.major,
            languagePreference: updated.languagePreference,
            notifyOrderUpdates: updated.notifyOrderUpdates,
            notifyPromotions: updated.notifyPromotions,
            referralCode: updated.referralCode,
          );
          _user = merged;
          _sessionCubit.setUser(merged);
          emit(
            state.copyWith(
              isUploadingAvatar: false,
              clearLocalAvatar: true,
              clearFailure: true,
            ),
          );
        },
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isUploadingAvatar: false,
          failure: UnknownFailure(message: e.toString()),
          clearLocalAvatar: true,
        ),
      );
    }
  }

  /// Returns the updated user on success so callers can refresh UI immediately.
  Future<UserEntity?> save() async {
    if (state.isUploadingAvatar || state.isSaving) return null;
    if (!(formKey.currentState?.validate() ?? false)) return null;

    emit(state.copyWith(isSaving: true, clearFailure: true));

    final fullName = nameController.text.trim();
    final phoneNumber = phoneController.text.trim();
    final university = universityController.text.trim();
    final major = specializationController.text.trim();

    final result = await _updateProfileUseCase(
      fullName: fullName,
      phoneCountryCode: phoneCountryCode,
      phoneNumber: phoneNumber,
      university: university,
      major: major,
    );

    return result.fold(
      onFailure: (failure) {
        emit(state.copyWith(isSaving: false, failure: failure));
        return null;
      },
      onSuccess: (updated) {
        final merged = _user.copyWith(
          id: updated.id.isNotEmpty ? updated.id : null,
          fullName: fullName,
          email: updated.email.trim().isNotEmpty ? updated.email : null,
          role: updated.role.isNotEmpty ? updated.role : null,
          phoneCountryCode: phoneCountryCode,
          phoneNumber: phoneNumber,
          avatarUrl: updated.avatarUrl ?? _user.avatarUrl,
          university: university,
          major: major,
          languagePreference: updated.languagePreference,
          notifyOrderUpdates: updated.notifyOrderUpdates,
          notifyPromotions: updated.notifyPromotions,
          referralCode: updated.referralCode,
        );
        _user = merged;
        _sessionCubit.setUser(merged);
        emit(state.copyWith(isSaving: false));
        return merged;
      },
    );
  }

  @override
  Future<void> close() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    universityController.dispose();
    specializationController.dispose();
    return super.close();
  }
}
