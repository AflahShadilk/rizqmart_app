import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/usecase/auth/signup_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_state.dart';

class SignupBloc extends Bloc<SignUpEvent, SignUpState> {
  final SignupUsecase signupUsecase;
  SignupBloc(this.signupUsecase) : super(SignUpIniatial()) {
    on<SignupSubmitted>(signUpfunction);
  }

  Future<void> signUpfunction(
      SignupSubmitted event, Emitter<SignUpState> emit) async {
    if (state is SignUploading) return;
    emit(SignUploading());
    if (event.password != event.conformPass) {
      emit(SignupFailure('Passwords do not match'));
      return;
    }
    try {
      final result = await signupUsecase(
          name: event.name, email: event.email, password: event.password);
      if (emit.isDone) return;
      result.fold((failure) => emit(SignupFailure(failure.message)),
          (_) => emit(SignUpSuccess('Account created successfully')));
    } catch (_) {
      if (!emit.isDone) {
        emit(SignupFailure('Unable to create your account. Please try again.'));
      }
    }
  }
}
