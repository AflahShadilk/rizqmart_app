import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/auth/welcome_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/auth/welcome_state.dart';

class OnboardingIndicator extends StatelessWidget {
  final int pageCount;
  const OnboardingIndicator({super.key, required this.pageCount});

  @override
  Widget build(BuildContext context) => BlocBuilder<WelcomeCubit, WelcomeState>(
        builder: (context, state) {
          final current = state is WelcomePageUpdated ? state.currentPage : 0;
          return Semantics(
            label: 'Page ${current + 1} of $pageCount',
            liveRegion: true,
            child: ExcludeSemantics(
                child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  pageCount,
                  (index) => AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: current == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: current == index
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(4)),
                      )),
            )),
          );
        },
      );
}
