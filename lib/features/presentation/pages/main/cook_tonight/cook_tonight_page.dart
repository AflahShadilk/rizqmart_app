import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/domain/entities/main/cook_tonight_result_entity.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_state.dart';
import 'package:rizqmart/features/presentation/pages/main/cook_tonight/cook_tonight_result_page.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/ai_loading_indicator.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/dish_input_field.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/popular_dish_chips.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/serving_selector.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/main_heading.dart';

class CookTonightPage extends StatefulWidget {
  final bool isRootTab;
  const CookTonightPage({super.key, this.isRootTab = false});

  @override
  State<CookTonightPage> createState() => _CookTonightPageState();
}

class _CookTonightPageState extends State<CookTonightPage> {
  final TextEditingController _dishController = TextEditingController();
  int _servings = 4;

  @override
  void dispose() {
    _dishController.dispose();
    super.dispose();
  }

  void _fetchIngredients(BuildContext blocContext) {
    final dish = _dishController.text.trim();
    if (dish.isEmpty) {
      ScaffoldMessenger.of(blocContext).showSnackBar(
        const SnackBar(content: Text('Please enter a dish name')),
      );
      return;
    }
    blocContext.read<CookTonightBloc>().add(
          FetchIngredientsEvent(dishName: dish, servings: _servings),
        );
  }

  void _openResult(BuildContext context, CookTonightResultEntity result) {
    final bloc = context.read<CookTonightBloc>();
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: CookTonightResultPage(result: result),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: context.cs.surface,
        appBar: AppBar(
          backgroundColor: context.cs.surface,
          elevation: 0,
          title: AppHeading(widget.isRootTab ? 'Rizq AI' : 'Cook Tonight'),
          automaticallyImplyLeading: false,
          leading: widget.isRootTab
              ? null
              : IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded,
                      color: context.cs.onSurface),
                  onPressed: () {
                    context
                        .read<CookTonightBloc>()
                        .add(const ResetCookTonightEvent());
                    Navigator.of(context).pop();
                  },
                ),
        ),
        body: BlocConsumer<CookTonightBloc, CookTonightState>(
          listener: (context, state) {
            if (widget.isRootTab &&
                (context.read<NavigationCubit>().state != NavigationCubit.ai ||
                    !(ModalRoute.of(context)?.isCurrent ?? false))) {
              return;
            }
            if (state is CookTonightError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: context.cs.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
            if (state is CookTonightLoaded) {
              _openResult(context, state.result);
            }
          },
          builder: (blocContext, state) {
            if (state is CookTonightLoading) {
              return const AiLoadingIndicator();
            }
            final searchView = _SearchView(
              controller: _dishController,
              servings: _servings,
              onServingsChanged: (v) => setState(() => _servings = v),
              onSubmit: () => _fetchIngredients(blocContext),
              onDishChipSelected: (dish) {
                _dishController.text = dish;
                _fetchIngredients(blocContext);
              },
            );
            if (widget.isRootTab && state is CookTonightLoaded) {
              return Column(children: [
                TextButton(
                  onPressed: () => _openResult(blocContext, state.result),
                  child: const Text('View ingredient results'),
                ),
                Expanded(child: searchView),
              ]);
            }
            return searchView;
          },
        ),
      ),
    );
  }
}

class _SearchView extends StatelessWidget {
  final TextEditingController controller;
  final int servings;
  final ValueChanged<int> onServingsChanged;
  final VoidCallback onSubmit;
  final ValueChanged<String> onDishChipSelected;

  const _SearchView({
    required this.controller,
    required this.servings,
    required this.onServingsChanged,
    required this.onSubmit,
    required this.onDishChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroBanner(),
          const SizedBox(height: 24),
          Text(
            "What's for dinner?",
            style: context.ts.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          DishInputField(controller: controller, onSubmitted: onSubmit),
          const SizedBox(height: 24),
          Text(
            'Servings',
            style: context.ts.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ServingSelector(
            initialValue: servings,
            onChanged: onServingsChanged,
          ),
          const SizedBox(height: 28),
          Text(
            'Popular dishes',
            style: context.ts.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          PopularDishChips(onDishSelected: onDishChipSelected),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onSubmit,
              icon: const Icon(Icons.auto_awesome_rounded, size: 20),
              label: const Text('Get Ingredients'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rizq AI hero: deep green easing into gold, with the sparkle badge.
class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const green = AppColors.primary500;
    const gold = AppColors.secondary500;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [green, Color.lerp(green, gold, 0.3)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RIZQ AI',
                    style: context.ts.labelMedium?.copyWith(
                        color: AppColors.secondary400,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Cook tonight',
                  style: context.ts.headlineSmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Enter any dish and we\'ll build your grocery list with AI.',
                  style: context.ts.bodyMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          ExcludeSemantics(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gold.withValues(alpha: 0.22),
                border: Border.all(color: gold.withValues(alpha: 0.6)),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 28, color: AppColors.secondary400),
            ),
          ),
        ],
      ),
    );
  }
}
