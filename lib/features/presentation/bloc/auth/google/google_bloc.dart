import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/constant/constants.dart';
import 'package:rizqmart/features/domain/usecase/auth/google_sign_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google.state.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GooogleAuthBloc extends Bloc<GooogleAuthEvent, GooogleAuthState> {
  final SignInWithGoogle signInWithGoogle;
  GooogleAuthBloc({required this.signInWithGoogle})
      : super(GooogleAuthInitial()) {
    on<SignInWithGoogleEvent>((event, emit) async {
      if (state is GooogleAuthLoading) return;
      emit(GooogleAuthLoading());
      try {
        final result = await signInWithGoogle();
        if (emit.isDone) return;
        await result.fold(
          (failure) async => emit(GooogleAuthFailure(failure.message)),
          (user) async {
            if (user == null) {
              emit(const GooogleAuthFailure('Sign-in cancelled'));
              return;
            }
            try {
              final preferences = await SharedPreferences.getInstance();
              await preferences.setBool(saveKey, true);
            } catch (_) {
              // Firebase owns session restoration; this legacy flag is only a hint.
            }
            if (!emit.isDone) emit(GooogleAuthSuccess(user));
          },
        );
      } catch (_) {
        if (!emit.isDone) {
          emit(const GooogleAuthFailure(
              'Unable to sign in with Google. Please try again.'));
        }
      }
    });
  }
}
