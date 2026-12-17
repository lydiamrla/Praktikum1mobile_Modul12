import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/local_db.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final ApiService api;
  final LocalDb db;

  AuthCubit(this.api, {LocalDb? db})
      : db = db ?? LocalDb.instance,
        super(const AuthState());

  Future<void> checkLogin() async {
    emit(state.copyWith(isChecking: true, error: null, message: null));
    final session = await db.getSession();

    if (session == null || (session['token'] as String?)?.isEmpty != false) {
      emit(state.copyWith(isChecking: false, clearUser: true));
      return;
    }

    // Tampilkan user dari SQLite dulu agar tetap login saat offline
    final localUser = User(
      id: int.parse(session['user_id'].toString()),
      name: session['name']?.toString() ?? '',
      email: session['email']?.toString() ?? '',
    );
    emit(state.copyWith(user: localUser, isChecking: false));

    // Verifikasi ulang ke server jika online
    try {
      final serverUser = await api.getMe();
      final token = session['token'] as String;
      await db.saveSession(token, serverUser);
      emit(state.copyWith(user: serverUser, isChecking: false));
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await db.clearSession();
        emit(state.copyWith(
          clearUser: true,
          isChecking: false,
          error: 'Sesi habis, silakan login ulang',
        ));
      }
      // Jika statusCode == 0 (offline/server mati), pertahankan localUser
    } catch (_) {}
  }

  Future<bool> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, error: null, message: null));
    try {
      final user = await api.login(email, password);
      emit(state.copyWith(
        user: user,
        isLoading: false,
        message: 'Login berhasil, selamat datang ${user.name}',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    emit(state.copyWith(isLoading: true, error: null, message: null));
    try {
      await api.register(name, email, password);
      emit(state.copyWith(
        isLoading: false,
        message: 'Registrasi berhasil, silakan login',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
      return false;
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(isLoading: true, error: null, message: null));
    try {
      await api.logout();
    } catch (_) {
      await db.clearSession();
    } finally {
      emit(state.copyWith(
        clearUser: true,
        isLoading: false,
        message: 'Berhasil logout',
      ));
    }
  }
}