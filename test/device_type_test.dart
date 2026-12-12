import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/presentation/widgets/common/page_responsive.dart';

void main() {
  for (final entry in {
    599.0: 'mobile',
    600.0: 'tablet',
    1023.0: 'tablet',
    1024.0: 'desktop'
  }.entries) {
    testWidgets(
        'responsive layout classifies width ${entry.key} as ${entry.value}',
        (tester) async {
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: Size(entry.key, 800)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(builder: (context) {
            final matches = [
              if (Responsive.isMobile(context)) 'mobile',
              if (Responsive.isTablet(context)) 'tablet',
              if (Responsive.isDesktop(context)) 'desktop',
            ];
            expect(matches, [entry.value]);
            return const SizedBox.shrink();
          }),
        ),
      ));
    });
  }
}
