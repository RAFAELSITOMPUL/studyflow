import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../data/models/user_model.dart';
import '../data/sources/local_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({UserModel? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  // Admin Credentials Labels
  static const String _adminId = "USR-001";
  static const String _adminName = "Administrator";
  static const String _adminEmail = "admin@gmail.com";
  static const String _adminPassword = "admin1234";
  static const String _adminNim = "10112233";
  static const String _adminMajor = "Sistem Informasi";
  static const String _adminSemester = "7";
  static const String _adminUniv = "Universitas StudyFlow";
  static const String _adminToken = "SF_AUTH_SECURE_TOKEN_778899";

  AuthNotifier() : super(AuthState()) {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    state = state.copyWith(isLoading: true);
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    
    if (userId != null) {
      final db = await LocalDatabase.instance.database;
      final maps = await db.query('users', where: 'id = ?', whereArgs: [userId]);
      
      if (maps.isNotEmpty) {
        state = state.copyWith(user: UserModel.fromMap(maps.first), isLoading: false);
        return;
      }
    }
    state = state.copyWith(isLoading: false);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      // Default Admin Login
      if (email == _adminEmail && password == _adminPassword) {
        final user = UserModel(
          id: _adminId,
          name: _adminName,
          email: email,
          nim: _adminNim,
          major: _adminMajor,
          semester: _adminSemester,
          university: _adminUniv,
          token: _adminToken,
        );

        final db = await LocalDatabase.instance.database;
        await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', user.id);

        state = state.copyWith(user: user, isLoading: false);
        return true;
      }

      state = state.copyWith(isLoading: false, error: "Email atau password salah");
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: "Terjadi kesalahan: ${e.toString()}");
      return false;
    }
  }

  Future<bool> register(UserModel user, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 2));
      
      final db = await LocalDatabase.instance.database;
      await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', user.id);

      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: "Registrasi gagal: ${e.toString()}");
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
