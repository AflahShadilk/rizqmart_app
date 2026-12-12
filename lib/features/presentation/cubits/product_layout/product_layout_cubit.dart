import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ProductLayout { grid, list }

/// Grid or list view for product collections, saved on the device so the
/// shopper's choice survives restarts.
class ProductLayoutCubit extends Cubit<ProductLayout> {
  static const prefsKey = 'product_layout_list';

  final Future<SharedPreferences> Function() _prefs;
  bool _changedByUser = false;

  ProductLayoutCubit({Future<SharedPreferences> Function()? prefs})
      : _prefs = prefs ?? SharedPreferences.getInstance,
        super(ProductLayout.grid);

  /// Applies the saved choice unless the user already changed it this run.
  Future<void> restore() async {
    try {
      final list = (await _prefs()).getBool(prefsKey);
      if (list != null && !_changedByUser && !isClosed) {
        emit(list ? ProductLayout.list : ProductLayout.grid);
      }
    } catch (_) {
      // Preferences unavailable: keep the grid.
    }
  }

  Future<void> select(ProductLayout layout) async {
    _changedByUser = true;
    if (layout == state) return;
    emit(layout);
    try {
      await (await _prefs()).setBool(prefsKey, layout == ProductLayout.list);
    } catch (_) {
      // Not saved; the choice still applies for this session.
    }
  }
}
