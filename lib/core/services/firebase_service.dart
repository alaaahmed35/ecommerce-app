import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // authentication
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // login
  Future<User?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // register
  Future<User?> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // cart
  CollectionReference _cartCollection(String uid) => _firestore.collection('users').doc(uid).collection('cart');

  // add to cart
  Future<void> addToCart({
    required String uid,
    required Map<String, dynamic> product,
    required int quantity,
  }) async {
    await _cartCollection(uid).doc(product['id'].toString()).set({
      ...product,
      'quantity': quantity,
      'addedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // update quantity of product
  Future<void> updateQuantity({
    required String uid,
    required String productId,
    required int newQuantity,
  }) async {
    if (newQuantity <= 0) {
      await removeFromCart(uid: uid, productId: productId);
      return;
    }
    await _cartCollection(uid).doc(productId).update({
      'quantity': newQuantity,
    });
  }

  // remove product
  Future<void> removeFromCart({
    required String uid,
    required String productId,
  }) async {
    await _cartCollection(uid).doc(productId).delete();
  }

  // stream listening to update UI without refresh
  Stream<List<Map<String, dynamic>>> getCartStream(String uid) {
    return _cartCollection(uid).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data()! as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // fav
  DocumentReference _favDoc(String uid, String productId) => _firestore.collection('users').doc(uid).collection('favorites').doc(productId);

  // toggle fav product
  Future<void> toggleFavorite({
    required String uid,
    required String productId,
  }) async {
    final doc = _favDoc(uid, productId);
    final snapshot = await doc.get();
    if (snapshot.exists) {
      await doc.delete();
    } else {
      await doc.set({'addedAt': FieldValue.serverTimestamp()});
    }
  }

  // stream listening to update UI without refresh
  Stream<bool> isFavorite(String uid, String productId) {
    return _favDoc(uid, productId).snapshots().map((doc) => doc.exists);
  }
}