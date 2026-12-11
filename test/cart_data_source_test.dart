import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/data/data_source/main/cart_data_source.dart';

class _UnexpectedFirestore extends Fake implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected Firestore access: ${invocation.memberName}');
}

class _UnexpectedAuth extends Fake implements FirebaseAuth {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected auth access: ${invocation.memberName}');
}

void main() {
  late CartDataSource source;
  setUp(() => source = CartDataSource(
        fireStore: _UnexpectedFirestore(),
        auth: _UnexpectedAuth(),
      ));

  test('empty user has no cart collection without contacting Firebase', () {
    expect(source.cartCollectionReference(''), isNull);
  });

  test('empty user receives one empty cart result and stream completes',
      () async {
    expect(await source.getCartItems('').toList(), [isEmpty]);
  });

  test('clearing an empty user cart performs no Firebase operation', () async {
    await source.clearCart('');
  });

  test('empty user cannot have a saved cart item', () async {
    expect(await source.isInCart(userId: '', cartItemId: 'product_variant_0'),
        isFalse);
  });

  test('removing an item for an empty user fails without contacting Firebase',
      () {
    expect(
      source.removeFromCart(userId: '', cartItemId: 'product_variant_0'),
      throwsA(isA<Exception>().having(
        (error) => error.toString(),
        'message',
        contains('User not logged in'),
      )),
    );
  });
}
