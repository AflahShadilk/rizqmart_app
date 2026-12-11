import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/user_profile_entities.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/delete_profile_photo_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/get_user_profile_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/update_profile_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/upload_profile_photo_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_state.dart';

/// Business logic supervising user profiles, including photo uploads and data updates.
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final GetUserProfileUsecase getUserProfileUsecase;
  final UpdateProfileUsecase updateProfileUsecase;
  final UploadProfilePhotoUsecase uploadProfilePhotoUsecase;
  final DeleteProfilePhotoUsecase deleteProfilePhotoUsecase;

  UserProfileBloc(
      {required this.getUserProfileUsecase,
      required this.uploadProfilePhotoUsecase,
      required this.updateProfileUsecase,
      required this.deleteProfilePhotoUsecase})
      : super(UserProfileInitialState()) {
    on<LoadUserProfileEvent>(onLoadUserProfile);
    on<UpdateUserProfileEvent>(onUpdateUserProfile);
    on<UploadProfilePhotoEvent>(onUploadProfilePhoto);
    on<DeleteProfilePhotoEvent>(onDeleteProfilePhoto);
  }

  /// Last profile shown, so a failed save or upload reports the error and
  /// then returns to the profile instead of leaving an error screen.
  UserProfileEntities? _last;

  void _loaded(UserProfileEntities profile, Emitter<UserProfileState> emit) {
    _last = profile;
    emit(UserProfileLoadedState(profile: profile));
  }

  void _fail(String message, Emitter<UserProfileState> emit) {
    emit(UserProfileErrorState(message: message));
    final last = _last;
    if (last != null) emit(UserProfileLoadedState(profile: last));
  }

  Future<void> onLoadUserProfile(
    LoadUserProfileEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    if (_last == null) emit(UserProfileLoadingState());

    final result = await getUserProfileUsecase.call(event.userId);
    result.fold(
      (failure) => _fail(failure.message, emit),
      (profile) => _loaded(profile, emit),
    );
  }

  Future<void> onUpdateUserProfile(
    UpdateUserProfileEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(UserProfileLoadingState());

    final result = await updateProfileUsecase.call(event.profile);
    result.fold(
      (failure) => _fail(failure.message, emit),
      (updatedProfile) => _loaded(updatedProfile, emit),
    );
  }

  Future<void> onUploadProfilePhoto(
    UploadProfilePhotoEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    final result =
        await uploadProfilePhotoUsecase.call(event.userId, event.file);
    result.fold(
      (failure) => _fail(failure.message, emit),
      (photoUrl) {
        emit(UserProfilePhotoUploadedState(photoUrl: photoUrl));
        add(LoadUserProfileEvent(userId: event.userId));
      },
    );
  }

  Future<void> onDeleteProfilePhoto(
    DeleteProfilePhotoEvent event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(UserProfileLoadingState());

    final result = await deleteProfilePhotoUsecase.call(event.userId);
    result.fold(
      (failure) => _fail(failure.message, emit),
      (_) => add(LoadUserProfileEvent(userId: event.userId)),
    );
  }
}
