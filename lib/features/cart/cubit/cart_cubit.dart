import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../state/cart_state.dart';


class CartCubit extends Cubit<CartState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  CartCubit() : super(CartState.initial()) {
    if (_uid != null) {
      _listenToCart();
    }
  }


  void _listenToCart() {
    _firestore
        .collection('users')
        .doc(_uid)
        .collection('cart')
        .snapshots()
        .listen((snapshot) {

      final items = snapshot.docs.map((doc) {
        final data = doc.data();
        data['docId'] = doc.id;
        data['quantity'] = data['quantity'] ?? 1;
        return data;
      }).toList();

      emit(state.copyWith(
        items: items,
      ));
    });
  }


  Future<void> addToCart(Map<String, dynamic> product) async {
    if (_uid == null) return;

    final docId = product['id'].toString();
    final ref = _firestore.collection('users').doc(_uid).collection('cart').doc(docId);

    final doc = await ref.get();
    if (doc.exists) {
      final qty = (doc['quantity'] ?? 1) as int;
      await ref.update({'quantity': qty + 1});
    } else {
      await ref.set({
        ...product,
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }


  Future<void> updateQuantity(String docId, int newQty) async {
    if (_uid == null) return;
    if (newQty <= 0) {
      await removeFromCart(docId);
    } else {
      await _firestore
          .collection('users')
          .doc(_uid)
          .collection('cart')
          .doc(docId)
          .update({'quantity': newQty});
    }
  }


  Future<void> removeFromCart(String docId) async {
    if (_uid == null) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('cart')
        .doc(docId)
        .delete();
  }
}