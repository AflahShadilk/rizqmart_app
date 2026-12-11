import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  final bool scrollable;
  const ProductGrid(
      {super.key, required this.products, this.auth, this.scrollable = false});

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final scale =
            (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.5);
        final columns = ((constraints.maxWidth + 12) / (160 * scale + 12))
            .floor()
            .clamp(1, 4);
        final rows = (products.length / columns).ceil();
        Widget buildRow(int row) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(columns * 2 - 1, (slot) {
              if (slot.isOdd) return const SizedBox(width: 12);
              final index = row * columns + slot ~/ 2;
              return Expanded(
                  child: index < products.length
                      ? ProductCard(
                          key: ValueKey(products[index].id),
                          product: products[index],
                          auth: auth)
                      : const SizedBox.shrink());
            }));
        if (!scrollable) {
          return Column(children: [
            for (var row = 0; row < rows; row++) ...[
              if (row > 0) const SizedBox(height: 12),
              buildRow(row),
            ],
          ]);
        }
        return ListView.separated(
          shrinkWrap: !scrollable,
          primary: false,
          physics: scrollable ? null : const NeverScrollableScrollPhysics(),
          itemCount: rows,
          separatorBuilder: (_, index) => const SizedBox(height: 12),
          itemBuilder: (context, row) => buildRow(row),
        );
      });
}
