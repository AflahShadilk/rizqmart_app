import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/usecase/auth/forgotpass_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_state.dart';

class ForgotBloc extends Bloc<ForgotEvent, ForgotState> {
  final ForgotpassUsecase forgotpassUsecase;
  ForgotBloc({required this.forgotpassUsecase}) : super(ForgotInitial()) {
    on<ForgotSubmitted>(sendingEmail);
  }

  Future<void> sendingEmail(
      ForgotSubmitted event, Emitter<ForgotState> emit) async {
    if (state is ForgotLoading) return;
    emit(ForgotLoading());
    try {
      final result = await forgotpassUsecase(event.emailId);
      if (emit.isDone) return;
      result.fold((failure) => emit(ForgotFailure(failure.message)),
          (_) => emit(ForgotSuccess('Password reset requested')));
    } catch (_) {
      if (!emit.isDone) {
        emit(ForgotFailure('Unable to send the reset link. Please try again.'));
      }
    }
  }
}
