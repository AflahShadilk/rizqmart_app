import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/usecase/main/coupon/get_active_coupons_usecase.dart';
import 'coupon_state.dart';

class AvailableCouponCubit extends Cubit<AvailableCouponState> {
  final GetActiveCouponsUseCase getActiveCouponsUseCase;
  bool _loading = false;
  AvailableCouponCubit({required this.getActiveCouponsUseCase})
      : super(AvailableCouponInitial());

  Future<void> loadCoupons() async {
    if (_loading || isClosed) return;
    _loading = true;
    emit(AvailableCouponLoading());
    try {
      final result = await getActiveCouponsUseCase();
      if (isClosed) return;
      result.fold((failure) => emit(AvailableCouponError(failure.message)),
          (coupons) => emit(AvailableCouponLoaded(coupons)));
    } catch (_) {
      if (!isClosed) {
        emit(AvailableCouponError('Unable to load offers. Please try again.'));
      }
    } finally {
      _loading = false;
    }
  }
}
