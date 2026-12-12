import 'package:flutter/material.dart';

/// Drill-down transition: the new page fades in while sliding a short way
/// from the right, and the old page eases a little to the left. Shorter and
/// calmer than the default zoom. No motion when the system asks for none.
class SharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const SharedAxisPageTransitionsBuilder();

  static final _enterSlide =
      Tween<Offset>(begin: const Offset(0.08, 0), end: Offset.zero);
  static final _exitSlide =
      Tween<Offset>(begin: Offset.zero, end: const Offset(-0.04, 0));

  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic);
    final exit = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic);
    return SlideTransition(
      position: _exitSlide.animate(exit),
      child: SlideTransition(
        position: _enterSlide.animate(enter),
        child: FadeTransition(opacity: enter, child: child),
      ),
    );
  }
}
