import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../state/fav_state.dart';


class FavoritesCubit extends Cubit<FavoritesState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  StreamSubscription<QuerySnapshot>? _favoritesListener;

  FavoritesCubit() : super(FavoritesState.initial()) {
    _setupAuthListener();
  }

  void _setupAuthListener() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      await _favoritesListener?.cancel();
      if (user == null) {
        emit(FavoritesState.initial());
        return;
      }

      final String uid = user.uid;
      _favoritesListener = _firestore
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .snapshots()
          .listen((snapshot) {
        final Set<String> favoriteIds = snapshot.docs.map((doc) => doc.id).toSet();
        emit(state.copyWith(favoriteIds: favoriteIds));
      });
    });
  }

  Future<void> toggleFavorite(String productId) async {
    if (_uid == null) return;

    final doc = _firestore.collection('users').doc(_uid).collection('favorites').doc(productId);
    final snapshot = await doc.get();

    if (snapshot.exists) {
      await doc.delete();
    } else {
      await doc.set({'addedAt': FieldValue.serverTimestamp()});
    }
  }

}