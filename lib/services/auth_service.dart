import 'package:supabase_flutter/supabase_flutter.dart';

/// Pembungkus tipis Supabase Auth agar layar tidak bergantung langsung
/// pada detail SDK. `Supabase.initialize` sudah dipanggil di main().
class AuthService {
  const AuthService._();

  static GoTrueClient get _auth => Supabase.instance.client.auth;

  static User? get currentUser => _auth.currentUser;

  static bool get isLoggedIn => _auth.currentSession != null;

  static Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  /// `username` disimpan ke user metadata; trigger `on_auth_user_created`
  /// di database akan menyalinnya ke `public.profiles`.
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
  }) => _auth.signUp(
    email: email,
    password: password,
    data: {'username': username},
  );

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) => _auth.signInWithPassword(email: email, password: password);

  static Future<void> signOut() => _auth.signOut();
}
