import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/constant/support_contact.dart';
import 'support_state.dart';

/// Opens the mail app to contact support about an order.
class SupportCubit extends Cubit<SupportState> {
  SupportCubit() : super(SupportInitial());

  Future<void> launchSupportEmail(String orderId) async {
    emit(SupportLaunching());
    final launched = await emailSupport(subject: 'Help with order #$orderId');
    emit(launched ? SupportLaunchSuccess() : SupportLaunchFailure());
  }
}
