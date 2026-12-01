import '../models/profile.dart';

/// Kontrak autentikasi. Buat `SupabaseAuthRepository` dari sini nanti.
abstract interface class AuthRepository {
  Profile? get currentUser;
  Future<Profile> signIn(String email, String password);
  Future<Profile> register(String name, String email, String password);
  Future<void> signOut();
}
