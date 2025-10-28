import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:assistant_juridique/services/auth_service.dart';

class ApiService {
  // Configuration selon votre environnement
  static const String baseUrl = 'http://127.0.0.1:8000'; // Android Emulator
  // static const String baseUrl = 'http://localhost:8000'; // iOS Simulator
  // static const String baseUrl = 'https://votre-api.com'; // Production

  /// Pose une question au système RAG
  /// Retourne la réponse formatée avec sources
  static Future<Map<String, dynamic>> askQuestion({
    required String question,
    String? conversationId,
  }) async {
    try {
      // Authentification Supabase
      final session = AuthService.getCurrentSession();
      if (session == null) {
        throw Exception('Utilisateur non authentifié');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/ask'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${session.accessToken}',
        },
        body: jsonEncode({
          'question': question,
          'conversation_id': conversationId,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('La requête a pris trop de temps. Réessayez.');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // ✅ Formater la réponse avec les sources si disponibles
        String formattedAnswer = data['answer'] ?? 'Réponse non disponible';
        
        // Ajouter les sources à la fin de la réponse
        if (data['sources'] != null && 
            data['sources'] is List && 
            (data['sources'] as List).isNotEmpty) {
          formattedAnswer += '\n\n━━━━━━━━━━━━━━━━━━━━';
          formattedAnswer += '\n📚 Sources consultées:\n\n';
          
          for (var i = 0; i < (data['sources'] as List).length; i++) {
            formattedAnswer += '${i + 1}. ${data['sources'][i]}\n\n';
          }
        }
        
        return {
          'answer': formattedAnswer,
          'conversation_id': data['conversation_id'],
          'status': data['status'] ?? 'success',
        };
      } else {
        throw Exception('Erreur API: ${response.statusCode} - ${response.body}');
      }
    } on http.ClientException {
      throw Exception('Impossible de se connecter à l\'API. Vérifiez votre connexion.');
    } catch (e) {
      print('❌ Erreur API Service: $e');
      throw Exception('Erreur de connexion avec l\'assistant juridique');
    }
  }

  /// Vérifie l'état de santé de l'API
  static Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('API non disponible');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  /// Force la synchronisation avec Supabase (admin)
  static Future<bool> syncWithSupabase() async {
    try {
      final session = AuthService.getCurrentSession();
      if (session == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/sync'),
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Erreur de synchronisation: $e');
      return false;
    }
  }

  /// Récupère l'historique des conversations (optionnel)
  static Future<List<dynamic>> getConversations() async {
    try {
      final session = AuthService.getCurrentSession();
      if (session == null) {
        throw Exception('Utilisateur non authentifié');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/conversations'),
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
}