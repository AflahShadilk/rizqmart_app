import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/user_profile_repository.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_state.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_state.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/apply_coupon_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/apply_coupon_state.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_address_section.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_bill_section.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_coupon_section.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_items_section.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_section.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/payment_selection_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

/// Review address, items, coupon and bill before choosing a payment method.
/// Totals come from [CheckoutCalculationCubit] and follow the live cart.
class CheckoutPage extends StatelessWidget {
  final FirebaseAuth? auth;
  final UserProfileRepository? profiles;

  const CheckoutPage({super.key, this.auth, this.profiles});

  @override
  Widget build(BuildContext context) {
    final firebaseAuth = auth ?? FirebaseAuth.instance;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
            create: (_) => CheckoutCubit(
                profiles: profiles ?? sl<UserProfileRepository>(),
                auth: firebaseAuth)),
        BlocProvider(create: (_) => CheckoutCalculationCubit()),
        BlocProvider(create: (_) => ApplyCouponCubit()),
      ],
      child: _CheckoutView(auth: firebaseAuth),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  final FirebaseAuth auth;
  const _CheckoutView({required this.auth});

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  List<AddressEntities>? _addresses;
  bool _addressFailed = false;

  String? get _userId => widget.auth.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    final addresses = context.read<AddressBloc>();
    _readAddresses(addresses.state);
    _loadAddresses();
    final catalog = context.read<DashBloc>();
    if (catalog.state is! LoadedProductState) {
      catalog.add(const LoadingProductsEvent());
    }
    final cart = context.read<CartBloc>().state;
    if (cart is CartLoadedState) _recalculate(cart.items);
  }

  void _loadAddresses() {
    final userId = _userId;
    if (userId == null) return;
    context.read<AddressBloc>().add(LoadAddressesEvent(userId: userId));
  }

  void _readAddresses(AddressState state) {
    if (state is AddressesLoadedState) {
      _addresses = state.addresses;
      _addressFailed = false;
      context.read<CheckoutCubit>().syncAddresses(state.addresses);
    } else if (state is AddressErrorState && _addresses == null) {
      // The shared bloc also reports location errors; only a failed list
      // load matters here.
      _addressFailed = true;
    }
  }

  /// Recomputes totals and drops a coupon the cart no longer qualifies for.
  void _recalculate(List<CartEntities> items) {
    final calc = context.read<CheckoutCalculationCubit>();
    final coupon = context.read<ApplyCouponCubit>();
    calc.calculate(items);
    coupon.revalidate(items, calc.state.deliveryFee);
    calc.calculate(items, coupon: coupon.state.appliedCoupon);
  }

  void _message(String text) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickCoupon(List<CartEntities> items) async {
    final applied = context.read<ApplyCouponCubit>();
    final picked = await showCouponSheet(context,
        items: items, appliedId: applied.state.appliedCoupon?.id);
    if (picked == null || !mounted) return;
    final calc = context.read<CheckoutCalculationCubit>();
    applied.applyCoupon(picked, items, calc.state.deliveryFee);
    calc.calculate(items, coupon: applied.state.appliedCoupon);
  }

  void _removeCoupon(List<CartEntities> items) {
    context.read<ApplyCouponCubit>().removeCoupon();
    context.read<CheckoutCalculationCubit>().calculate(items);
  }

  Future<void> _changeAddress() async {
    final userId = _userId;
    if (userId == null) return;
    final selected =
        await Navigator.pushNamed(context, AppRoutes.selectAddress, arguments: {
      'userId': userId,
      'selectedAddressId': context.read<CheckoutCubit>().state.address?.id,
    });
    if (!mounted) return;
    if (selected is AddressEntities) {
      context.read<CheckoutCubit>().selectAddress(selected);
    }
    // Addresses may have been added, edited or deleted on that page.
    _loadAddresses();
  }

  Future<void> _addAddress() async {
    final userId = _userId;
    if (userId == null) return;
    await Navigator.pushNamed(context, AppRoutes.addAddress, arguments: userId);
    if (mounted) _loadAddresses();
  }

  Future<void> _continue(List<CartEntities> items) async {
    final order = await context.read<CheckoutCubit>().prepareOrder(
          items: items,
          totals: context.read<CheckoutCalculationCubit>().state,
          coupon: context.read<ApplyCouponCubit>().state.appliedCoupon,
        );
    if (order == null || !mounted) return;
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => PaymentSelectionPage(order: order)));
  }

  Widget _body(List<CartEntities> items, List<CartLine> lines) {
    return ListView(
      padding: context.pagePadding,
      children: [
        BlocBuilder<CheckoutCubit, CheckoutState>(
          buildWhen: (a, b) => a.address != b.address,
          builder: (context, checkout) => CheckoutAddressSection(
            addresses: _addresses,
            selected: checkout.address,
            loadFailed: _addressFailed,
            onChange: _changeAddress,
            onAdd: _addAddress,
            onRetry: () {
              setState(() => _addressFailed = false);
              _loadAddresses();
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        CheckoutItemsSection(
            lines: lines, onEditCart: () => Navigator.pop(context)),
        const SizedBox(height: AppSpacing.md),
        BlocBuilder<ApplyCouponCubit, ApplyCouponState>(
          builder: (context, coupon) => CheckoutCouponSection(
            applied: coupon.appliedCoupon,
            discount: coupon.discount,
            onPick: () => _pickCoupon(items),
            onRemove: () => _removeCoupon(items),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        CheckoutSection(
          title: 'Delivery instructions',
          child: TextFormField(
            initialValue: context.read<CheckoutCubit>().state.deliveryNotes,
            maxLength: CheckoutCubit.notesMaxLength,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'Optional, e.g. ring the bell',
              border: OutlineInputBorder(),
            ),
            onChanged: context.read<CheckoutCubit>().setNotes,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        BlocBuilder<CheckoutCalculationCubit, CheckoutCalculationState>(
          builder: (context, totals) => CheckoutBillSection(totals: totals),
        ),
      ],
    );
  }

  Widget _payBar(List<CartEntities> items, List<CartLine> lines) {
    final blocked = lines.any((line) => line.problem != null);
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, checkout) =>
          BlocBuilder<CheckoutCalculationCubit, CheckoutCalculationState>(
        builder: (context, totals) {
          final hint = blocked
              ? 'Fix the items in your cart to continue'
              : checkout.address == null
                  ? 'Add a delivery address to continue'
                  : null;
          final enabled = hint == null && !checkout.preparing;
          return Material(
            color: context.cs.surfaceContainer,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hint != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(hint,
                            style: context.ts.bodySmall
                                ?.copyWith(color: context.cs.error)),
                      ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text('To pay', style: context.ts.bodyMedium),
                        Text(rupees(totals.totalCost),
                            style: context.ts.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton(
                      onPressed: enabled ? () => _continue(items) : null,
                      style: FilledButton.styleFrom(
                          minimumSize:
                              const Size.fromHeight(AppSpacing.touchTarget)),
                      child: checkout.preparing
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  semanticsLabel: 'Preparing order'))
                          : const Text('Continue to payment'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AddressBloc, AddressState>(
            listener: (_, state) => setState(() => _readAddresses(state))),
        BlocListener<CartBloc, CartState>(listener: (_, state) {
          if (state is CartLoadedState) _recalculate(state.items);
          if (state is CartErrorState) _message(state.message);
        }),
        BlocListener<ApplyCouponCubit, ApplyCouponState>(
            listenWhen: (_, state) => state.error != null,
            listener: (_, state) => _message(state.error!)),
        BlocListener<CheckoutCubit, CheckoutState>(
            listenWhen: (a, b) => b.error != null && a.error != b.error,
            listener: (context, state) {
              _message(state.error!);
              context.read<CheckoutCubit>().clearError();
            }),
      ],
      child: ResponsiveWrapper(
        child: BlocBuilder<CartBloc, CartState>(
          buildWhen: (_, state) => state is! CartErrorState,
          builder: (context, cart) {
            final items = cart is CartLoadedState ? cart.items : null;
            return BlocBuilder<DashBloc, DashState>(
              builder: (context, catalog) {
                final lines = items == null
                    ? const <CartLine>[]
                    : cartLines(
                        items,
                        catalog is LoadedProductState
                            ? catalog.products
                            : null);
                return Scaffold(
                  appBar: AppBar(title: const Text('Checkout')),
                  body: items != null
                      ? _body(items, lines)
                      : cart is CartEmptyState
                          ? AppStateView(
                              icon: Icons.shopping_cart_outlined,
                              title: 'Your cart is empty',
                              message: 'Add items before checking out.',
                              actionLabel: 'Back to cart',
                              onAction: () => Navigator.pop(context))
                          : const Center(
                              child: CircularProgressIndicator(
                                  semanticsLabel: 'Loading cart')),
                  bottomNavigationBar:
                      items == null ? null : _payBar(items, lines),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
