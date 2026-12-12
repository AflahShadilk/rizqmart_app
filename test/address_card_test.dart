import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/pages/main/address/widget/address_card.dart';
import 'helpers/home_test_app.dart';

void main() {
  Widget app(HomeAddressBloc bloc, List<AddressEntities> addresses,
          {VoidCallback? onEdit, double textScale = 1, bool dark = false}) =>
      MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!),
        home: BlocProvider<AddressBloc>.value(
          value: bloc,
          child: Scaffold(
            body: ListView(padding: const EdgeInsets.all(16), children: [
              for (final address in addresses)
                AddressCard(
                    address: address,
                    userId: 'offline',
                    onEdit: onEdit ?? () {}),
            ]),
          ),
        ),
      );

  testWidgets('menu sets default, edits and deletes with confirmation',
      (tester) async {
    final bloc = HomeAddressBloc();
    addTearDown(bloc.close);
    var edits = 0;
    await tester.pumpWidget(
        app(bloc, [fixtureAddress, otherAddress], onEdit: () => edits++));
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);

    await tester.tap(find.byTooltip('Address options for Offline User').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set as default'));
    await tester.pumpAndSettle();
    expect(bloc.events.whereType<SetDefaultAddressEvent>().single.addressId,
        'work');

    await tester.tap(find.byTooltip('Address options for Offline User').first);
    await tester.pumpAndSettle();
    expect(find.text('Set as default'), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edits, 1);

    await tester.tap(find.byTooltip('Address options for Offline User').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bloc.events.whereType<DeleteAddressEvent>(), isEmpty);
    await tester.tap(find.byTooltip('Address options for Offline User').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(
        bloc.events.whereType<DeleteAddressEvent>().single.addressId, 'work');
  });

  for (final dark in [false, true]) {
    testWidgets('address cards fit 320px at 200% text, dark=$dark',
        (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = HomeAddressBloc();
      addTearDown(bloc.close);
      await tester.pumpWidget(
          app(bloc, [fixtureAddress, otherAddress], textScale: 2, dark: dark));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
