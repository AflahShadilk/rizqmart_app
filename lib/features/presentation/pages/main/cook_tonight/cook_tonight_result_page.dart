import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/constant/support_contact.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/cook_tonight_result_entity.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/utils/cook_tonight/ingredient_matcher.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/cubits/cook_tonight/recipe_cart_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/empty_result_view.dart';
import 'package:rizqmart/features/presentation/widgets/common/sticky_total_bar.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/ingredient_match_card.dart';

/// AI ingredient list matched against the store catalog. Nothing reaches the
/// cart until the shopper picks products and presses Add to cart.
class CookTonightResultPage extends StatelessWidget {
  final CookTonightResultEntity result;
  final RecipeCartCubit Function()? createCubit;
  final FirebaseAuth? auth;
  final Future<bool> Function({String? subject}) sendReport;

  const CookTonightResultPage(
      {super.key,
      required this.result,
      this.createCubit,
      this.auth,
      this.sendReport = emailSupport});

  void _back(BuildContext context) {
    context.read<CookTonightBloc>().add(const ResetCookTonightEvent());
    Navigator.of(context).pop();
  }

  /// Play requires a way to report offensive AI output; reports go to the
  /// app's support mailbox.
  Future<void> _report(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened =
        await sendReport(subject: 'Rizq AI report: ${result.dishName}');
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('No email app found. Write to $supportEmail.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ingredients'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => _back(context),
          ),
          actions: [
            IconButton(
              tooltip: 'Report AI result',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => _report(context),
            ),
          ],
        ),
        body: result.ingredients.isEmpty
            ? EmptyResultView(onRetry: () => _back(context))
            : BlocProvider(
                create: (_) =>
                    createCubit?.call() ?? RecipeCartCubit(sl(), sl()),
                child: _MatchedIngredients(result: result, auth: auth),
              ),
      ),
    );
  }
}

class _Pick {
  int candidate = 0;
  int quantity = 1;
  bool selected;

  _Pick(this.selected);
}

class _MatchedIngredients extends StatefulWidget {
  final CookTonightResultEntity result;
  final FirebaseAuth? auth;

  const _MatchedIngredients({required this.result, this.auth});

  @override
  State<_MatchedIngredients> createState() => _MatchedIngredientsState();
}

class _MatchedIngredientsState extends State<_MatchedIngredients> {
  List<ProductEntities>? _catalog;
  List<IngredientMatch> _matches = const [];
  final Map<int, _Pick> _picks = {};

  @override
  void initState() {
    super.initState();
    final dash = context.read<DashBloc>();
    if (dash.state is DashInitialState) dash.add(const LoadingProductsEvent());
  }

  /// Re-matches only when the catalog list itself changes. Live catalog
  /// updates keep the shopper's picks.
  void _sync(DashState state) {
    if (state is! LoadedProductState || identical(state.products, _catalog)) {
      return;
    }
    _catalog = state.products;
    _matches =
        IngredientMatcher.match(widget.result.ingredients, state.products);
  }

  List<CartEntities> _cartItems(CartState state) =>
      state is CartLoadedState ? state.items : const [];

  int _inCart(List<CartEntities> cart, ProductMatch match) => cart
      .where((item) =>
          item.id == match.product.id &&
          item.variantIndex == match.variantIndex)
      .fold(0, (sum, item) => sum + item.count);

  _Pick _pick(int index, List<CartEntities> cart) =>
      _picks.putIfAbsent(index, () {
        final match = _matches[index];
        final first = match.found ? match.candidates.first : null;
        return _Pick(first != null &&
            first.inStock &&
            first.maxQuantity - _inCart(cart, first) > 0);
      });

  ProductMatch? _chosen(int index, List<CartEntities> cart) {
    final match = _matches[index];
    if (!match.found) return null;
    final pick = _pick(index, cart);
    if (pick.candidate >= match.candidates.length) pick.candidate = 0;
    return match.candidates[pick.candidate];
  }

  /// Selected products, merged when two ingredients chose the same one and
  /// capped by what the cart can still take.
  List<RecipeCartPick> _selected(List<CartEntities> cart) {
    final merged = <String, RecipeCartPick>{};
    for (var i = 0; i < _matches.length; i++) {
      final pick = _pick(i, cart);
      final product = _chosen(i, cart);
      if (product == null || !pick.selected) continue;
      final room = product.maxQuantity - _inCart(cart, product);
      if (!product.inStock || room <= 0) continue;
      final before = merged[product.cartItemId]?.quantity ?? 0;
      final total = before + pick.quantity;
      merged[product.cartItemId] =
          RecipeCartPick(product, total > room ? room : total);
    }
    return merged.values.toList();
  }

  void _add(List<RecipeCartPick> picks, List<CartEntities> cart) {
    if ((widget.auth ?? FirebaseAuth.instance).currentUser == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text('Sign in to add these to your cart.'),
          action: SnackBarAction(
              label: 'Sign in',
              onPressed: () => AppNavigation.showSignIn(context)),
        ));
      return;
    }
    context.read<RecipeCartCubit>().addAll(picks, cart);
  }

  void _onCartResult(BuildContext context, RecipeCartState state) {
    if (state is! RecipeCartDone) return;
    // Unselect what reached the cart so a second press cannot add it again.
    final failed = state.failedIds;
    final cart = _cartItems(context.read<CartBloc>().state);
    setState(() {
      for (var i = 0; i < _matches.length; i++) {
        final product = _chosen(i, cart);
        if (product != null && !failed.contains(product.cartItemId)) {
          _pick(i, cart).selected = false;
        }
      }
    });
    final String message;
    if (state.failed.isEmpty) {
      message = state.added == 1
          ? 'Added 1 product to cart'
          : 'Added ${state.added} products to cart';
    } else if (state.added == 0) {
      message = 'Could not add to cart. Please try again.';
    } else {
      message =
          'Added ${state.added}. Could not add ${state.failed.join(', ')}.';
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        action: state.added > 0
            ? SnackBarAction(
                label: 'View cart',
                onPressed: () =>
                    AppNavigation.openTab(context, NavigationCubit.cart))
            : null,
      ));
  }

  Future<void> _changeProduct(int index, List<CartEntities> cart) async {
    final match = _matches[index];
    final current = _pick(index, cart).candidate;
    final chosen = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: Text('Possible matches for ${match.ingredient.name}',
                  style: Theme.of(sheetContext).textTheme.titleMedium),
            ),
            for (var i = 0; i < match.candidates.length; i++)
              ListTile(
                selected: i == current,
                leading: Icon(i == current
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked),
                title: Text(match.candidates[i].product.name),
                subtitle: Text([
                  if (match.candidates[i].values.unit.isNotEmpty)
                    match.candidates[i].values.unit,
                  '₹${match.candidates[i].price.toStringAsFixed(2)}',
                  if (!match.candidates[i].inStock) 'Out of stock',
                ].join(' · ')),
                onTap: () => Navigator.of(sheetContext).pop(i),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || chosen == current || !mounted) return;
    final product = match.candidates[chosen];
    setState(() {
      _pick(index, cart)
        ..candidate = chosen
        ..quantity = 1
        ..selected =
            product.inStock && product.maxQuantity - _inCart(cart, product) > 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<DashBloc>().state;
    final cartState = context.watch<CartBloc>().state;
    final adding = context.watch<RecipeCartCubit>().state is RecipeCartAdding;
    _sync(dash);
    final cart = _cartItems(cartState);
    final searched = _catalog != null;
    final ingredients = widget.result.ingredients;
    final picks = searched ? _selected(cart) : const <RecipeCartPick>[];
    return BlocListener<RecipeCartCubit, RecipeCartState>(
      listener: _onCartResult,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _DishHeader(result: widget.result),
                const SizedBox(height: AppSpacing.md),
                const _AiNotice(),
                const SizedBox(height: AppSpacing.lg),
                if (searched)
                  _FoundSummary(
                      found: _matches.where((m) => m.found).length,
                      total: ingredients.length)
                else if (dash is FailureLoadingProductState)
                  _StoreError(
                      onRetry: () => context
                          .read<DashBloc>()
                          .add(const LoadingProductsEvent()))
                else
                  const _CheckingStore(),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < ingredients.length; i++)
                  if (searched)
                    _matchCard(i, cart, adding)
                  else
                    IngredientMatchCard(ingredient: ingredients[i]),
              ],
            ),
          ),
          if (searched)
            _AddBar(
              picks: picks,
              adding: adding,
              onAdd: () => _add(picks, cart),
            ),
        ],
      ),
    );
  }

  Widget _matchCard(int index, List<CartEntities> cart, bool adding) {
    final match = _matches[index];
    final pick = _pick(index, cart);
    final product = _chosen(index, cart);
    return IngredientMatchCard(
      ingredient: match.ingredient,
      product: product,
      searched: true,
      canChange: match.candidates.length > 1,
      inCart: product == null ? 0 : _inCart(cart, product),
      selected: pick.selected,
      quantity: pick.quantity,
      enabled: !adding,
      onSelected: (value) => setState(() => pick.selected = value),
      onQuantityChanged: (value) => setState(() => pick.quantity = value),
      onChange: () => _changeProduct(index, cart),
    );
  }
}

class _DishHeader extends StatelessWidget {
  final CookTonightResultEntity result;

  const _DishHeader({required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [scheme.primaryContainer, scheme.secondaryContainer]),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius + 4)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 24,
              backgroundColor: scheme.surface,
              child: Icon(Icons.restaurant_rounded, color: scheme.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.dishName,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer)),
                const SizedBox(height: 2),
                Text(
                    '${result.servings} servings · '
                    '${result.ingredients.length} ingredients',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color:
                            scheme.onPrimaryContainer.withValues(alpha: 0.8))),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _AiNotice extends StatelessWidget {
  const _AiNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.auto_awesome_outlined,
            size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'AI-generated list. Check amounts and allergens before you buy. '
            'Store products are possible matches, so review each one.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _CheckingStore extends StatelessWidget {
  const _CheckingStore();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Checking the store…',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          const LinearProgressIndicator(),
        ],
      );
}

class _StoreError extends StatelessWidget {
  final VoidCallback onRetry;

  const _StoreError({required this.onRetry});

  @override
  Widget build(BuildContext context) => Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          Text('Could not check the store.',
              style: Theme.of(context).textTheme.titleSmall),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      );
}

class _FoundSummary extends StatelessWidget {
  final int found;
  final int total;

  const _FoundSummary({required this.found, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$found of $total found in store',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.sm),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
                value: total == 0 ? 0 : found / total, minHeight: 6),
          ),
        ),
      ],
    );
  }
}

class _AddBar extends StatelessWidget {
  final List<RecipeCartPick> picks;
  final bool adding;
  final VoidCallback onAdd;

  const _AddBar(
      {required this.picks, required this.adding, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final total = picks.fold<double>(
        0, (sum, pick) => sum + pick.match.price * pick.quantity);
    final count = picks.length;
    return StickyTotalBar(
      label: 'Estimated total',
      amount: total,
      onPressed: count > 0 && !adding ? onAdd : null,
      action: Row(mainAxisSize: MainAxisSize.min, children: [
        adding
            ? const SizedBox.square(
                dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.add_shopping_cart, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(adding
              ? 'Adding…'
              : count == 0
                  ? 'Select products'
                  : 'Add $count to cart'),
        ),
      ]),
    );
  }
}
