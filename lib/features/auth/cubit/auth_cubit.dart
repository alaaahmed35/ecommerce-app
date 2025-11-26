import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firebase_service.dart';
import '../state/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  final FirebaseService _firebaseService = FirebaseService();

  // login
  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _firebaseService.login(email, password);
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthError('Unexpected error occurred'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // register
  Future<void> register(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _firebaseService.register(email, password);
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthError('Failed to create account'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // logout
  Future<void> logout() async {
    await _firebaseService.logout();
    emit(AuthInitial());
  }
}