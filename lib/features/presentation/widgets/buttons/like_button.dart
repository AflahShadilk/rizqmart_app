import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

class LikeButton extends StatefulWidget {
  final String productId;
  final String productName;
  final String? brand;
  final List<Map<String, dynamic>> variantDetails;
  final bool initialValue;
  final int selectedVariantIndex;
  final FirebaseAuth? auth;
  const LikeButton(
      {super.key,
      required this.productId,
      required this.productName,
      this.brand,
      required this.variantDetails,
      this.initialValue = false,
      this.selectedVariantIndex = 0,
      this.auth});
  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool _pending = false;
  late bool _favorite = widget.initialValue;
  String get _baseId => widget.productId.split('_variant_').first;
  String get _itemId => '${_baseId}_variant_${widget.selectedVariantIndex}';

  bool? _savedIn(WishListState state) => state is LoadedWishListState
      ? state.items.any((item) => item.id == _itemId)
      : state is InitializeWishListState
          ? state.item.any((item) => item.id == _itemId)
          : null;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<WishListBloc, WishListState>(
        buildWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType ||
            _savedIn(previous) != _savedIn(current),
        listener: (context, state) {
          if (state is LoadedWishListState ||
              state is FailureWishListState ||
              state is InitializeWishListState) {
            setState(() => _pending = false);
          }
        },
        builder: (context, state) {
          if (state is LoadedWishListState) {
            _favorite = state.items.any((item) => item.id == _itemId);
          }
          if (state is InitializeWishListState) {
            _favorite = state.item.any((item) => item.id == _itemId);
          }
          final valid = widget.selectedVariantIndex >= 0 &&
              widget.selectedVariantIndex < widget.variantDetails.length;
          return IconButton(
            tooltip: _favorite
                ? 'Remove ${widget.productName} from wishlist'
                : 'Save ${widget.productName} to wishlist',
            isSelected: _favorite,
            onPressed: !valid || _pending
                ? null
                : () {
                    final user =
                        (widget.auth ?? FirebaseAuth.instance).currentUser;
                    if (user == null) {
                      AppNavigation.showSignIn(context);
                      return;
                    }
                    setState(() => _pending = true);
                    final variant =
                        widget.variantDetails[widget.selectedVariantIndex];
                    context.read<WishListBloc>().add(ToggleWishListEvent(
                        _itemId,
                        '${widget.productName} - ${variant['unitName'] ?? ''}',
                        widget.brand ?? '',
                        widget.variantDetails,
                        widget.selectedVariantIndex,
                        user.uid));
                  },
            icon: Icon(
                _favorite ? Icons.favorite : Icons.favorite_border_outlined,
                color: _favorite ? Theme.of(context).colorScheme.error : null,
                size: 22),
          );
        },
      );
}
