import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/constant/constants.dart';
import 'package:rizqmart/features/domain/usecase/auth/signin_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SigninBloc extends Bloc<SignInEvent, SignInState> {
  final SigninUsecase signinUsecase;
  SigninBloc({required this.signinUsecase}) : super(SignInInitializeState()) {
    on<SignInSubmittedEvent>(checkingStatus);
  }

  Future<void> checkingStatus(
      SignInSubmittedEvent event, Emitter<SignInState> emit) async {
    if (state is SignInLoadingState) return;
    emit(SignInLoadingState());
    try {
      final result =
          await signinUsecase(email: event.emailId, password: event.password);
      if (emit.isDone) return;
      await result.fold(
        (failure) async => emit(SignInFailureState(failure.message)),
        (user) async {
          try {
            final preferences = await SharedPreferences.getInstance();
            await preferences.setBool(saveKey, true);
          } catch (_) {
            // Firebase owns session restoration; this legacy flag is only a hint.
          }
          if (!emit.isDone) emit(SignInSuccessState('Signed in', user: user));
        },
      );
    } catch (_) {
      if (!emit.isDone) {
        emit(SignInFailureState('Unable to sign in. Please try again.'));
      }
    }
  }
}
