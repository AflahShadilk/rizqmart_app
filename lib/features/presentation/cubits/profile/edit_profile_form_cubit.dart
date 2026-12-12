import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/user_profile_entities.dart';
import 'package:rizqmart/features/presentation/cubits/profile/edit_profile_form_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_state.dart';

/// Cubit capturing updated profile texts and integrating with the UserProfileBloc for commits.
class EditProfileFormCubit extends Cubit<EditProfileFormState> {
  final UserProfileBloc profileBloc;

  EditProfileFormCubit({required this.profileBloc})
      : super(const EditProfileFormInitial());

  void saveProfile({
    required String name,
    required String email,
    required String phone,
    required String bio,
    required DateTime? dateOfBirth,
    required String? gender,
  }) {
    final current = profileBloc.state;
    if (current is! UserProfileLoadedState || current.profile.userId.isEmpty) {
      emit(const EditProfileFormError('Your profile is not loaded yet.'));
      return;
    }
    final userId = current.profile.userId;
    final photoUrl = current.profile.photoUrl;

    final updatedProfile = UserProfileEntities(
      userId: userId,
      name: name.trim(),
      email: email,
      phoneNumber: phone.trim().isEmpty ? null : phone.trim(),
      photoUrl: photoUrl,
      bio: bio.trim().isEmpty ? null : bio.trim(),
      dateOfBirth: dateOfBirth,
      gender: gender,
      updatedAt: DateTime.now(),
    );

    profileBloc.add(UpdateUserProfileEvent(profile: updatedProfile));
    emit(const EditProfileFormSuccess());
  }
}
