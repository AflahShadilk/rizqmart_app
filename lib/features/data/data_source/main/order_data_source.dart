import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rizqmart/features/data/model/main/order_firestore_model.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';

/// Remote data source for handling order placement, retrieval, and status updates via Firestore.
class OrderDataSource {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String get currentUserId => auth.currentUser?.uid ?? '';

  Future<String> placeOrder(OrderFirestoreModel order) async {
    try {
      DocumentReference docRef;
      if (order.orderId.isNotEmpty) {
        docRef = firestore.collection('orders').doc(order.orderId);
      } else {
        docRef = firestore.collection('orders').doc();
      }

      await docRef.set({
        ...order.toMap(),
        'orderId': docRef.id,
        'userName': order.userName,
        'userEmail': order.userEmail,
        'userPhone': order.userPhone,
        'deliveryNotes': order.deliveryNotes,
      }, SetOptions(merge: true));

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to place order: $e');
    }
  }

  Future<void> deleteOrder(String orderId) async {
    try {
      await firestore.collection('orders').doc(orderId).delete();
    } catch (e) {
      throw Exception('Failed to delete order: $e');
    }
  }

  Future<void> clearUserCart(String userId) async {
    try {
      final batch = firestore.batch();
      final cartRef =
          firestore.collection('users').doc(userId).collection('cart');

      final snapshot = await cartRef.get();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  Future<List<DocumentSnapshot>> getUserOrders() async {
    try {
      final snapshot = await firestore
          .collection('orders')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs;
    } catch (e) {
      if (e.toString().contains('requires an index')) {}
      throw Exception('Failed to get orders: $e');
    }
  }

  Future<DocumentSnapshot> getOrderById(String orderId) async {
    try {
      return await firestore.collection('orders').doc(orderId).get();
    } catch (e) {
      throw Exception('Failed to get order: $e');
    }
  }

  /// Marks the order cancelled only while it is still in a cancellable
  /// status. Refunds are credited separately by the cancel use case.
  Future<void> cancelOrder(String orderId) async {
    try {
      await firestore.runTransaction((transaction) async {
        final orderRef = firestore.collection('orders').doc(orderId);
        final orderDoc = await transaction.get(orderRef);

        if (!orderDoc.exists) {
          throw Exception('Order does not exist!');
        }

        final orderData = orderDoc.data() as Map<String, dynamic>;
        final currentStatus =
            (orderData['status'] as String? ?? '').trim().toLowerCase();

        if (!OrderProgress.cancellableStatuses.contains(currentStatus)) {
          throw Exception('Order can no longer be cancelled');
        }

        transaction.update(orderRef, {
          'status': 'cancelled',
          'cancelledAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }
}
