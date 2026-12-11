import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_state.dart';
import 'package:rizqmart/features/presentation/widgets/common/page_responsive.dart';
import 'notification_dropdown.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key});

  void _show(BuildContext context) {
    FocusScope.of(context).unfocus();
    final bloc = context.read<NotificationBloc>();
    Widget preview(BuildContext modalContext) => BlocProvider.value(
        value: bloc,
        child:
            NotificationDropdown(onClose: () => Navigator.pop(modalContext)));
    if (Responsive.isMobile(context)) {
      showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (modalContext) => FractionallySizedBox(
              heightFactor: 0.85, child: preview(modalContext)));
    } else {
      showDialog<void>(
          context: context,
          builder: (modalContext) => Dialog(
              alignment: Alignment.topRight,
              child: SizedBox(
                  width: 420,
                  height: math.min(MediaQuery.sizeOf(context).height * .8, 600),
                  child: preview(modalContext))));
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
        final count = state is NotificationLoadedState ? state.unreadCount : 0;
        return IconButton(
            tooltip: 'Notifications, $count unread',
            onPressed: () => _show(context),
            icon: ExcludeSemantics(
                child: Badge(
                    isLabelVisible: count > 0,
                    label: Text(count > 99 ? '99+' : '$count'),
                    child: const Icon(Icons.notifications_none_outlined))));
      });
}
