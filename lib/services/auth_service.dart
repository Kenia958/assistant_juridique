import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:assistant_juridique/utils/supabase_config.dart';

class AuthService {
  // Inscription avec email et mot de passe
  static Future<AuthResponse> signUp(String email, String password) async {
    try {
      final response = await SupabaseConfig.client.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      throw e;
    }
  }

  // Connexion avec email et mot de passe
  static Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await SupabaseConfig.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      throw e;
    }
  }

  // Déconnexion
  static Future<void> signOut() async {
    try {
      await SupabaseConfig.client.auth.signOut();
    } catch (e) {
      throw e;
    }
  }

  // Vérifier si l'utilisateur est connecté
  static bool get isLoggedIn {
    return SupabaseConfig.client.auth.currentUser != null;
  }

  // Vérifier si l'email est confirmé
  static bool get isEmailVerified {
    final user = SupabaseConfig.client.auth.currentUser;
    return user?.emailConfirmedAt != null;
  }

  // Obtenir l'utilisateur actuel
  static User? get currentUser {
    return SupabaseConfig.client.auth.currentUser;
  }

  // Stream pour écouter les changements d'authentification
  static Stream<AuthState> get authStateChanges {
    return SupabaseConfig.client.auth.onAuthStateChange;
  }
   static Session? getCurrentSession() {
    return SupabaseConfig.client.auth.currentSession;
  }
}