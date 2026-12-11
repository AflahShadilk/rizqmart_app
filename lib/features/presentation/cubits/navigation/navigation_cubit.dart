import 'package:flutter_bloc/flutter_bloc.dart';

class NavigationCubit extends Cubit<int> {
  static const home = 0;
  static const explore = 1;
  static const ai = 2;
  static const cart = 3;
  static const account = 4;
  static const tabCount = 5;

  NavigationCubit() : super(home);

  void updateIndex(int index) {
    if (index >= 0 && index < tabCount) emit(index);
  }

  int get currentIndex => state;
}
