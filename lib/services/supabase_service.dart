import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:assistant_juridique/models/law.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Récupérer toutes les lois
  Future<List<Law>> getLaws() async {
    try {
      final response = await _client
          .from('laws')
          .select()
          .order('lastUpdated', ascending: false);

      return _mapResponseToLaws(response);
    } catch (e) {
      throw Exception('Erreur lors de la récupération des lois: $e');
    }
  }

  // Rechercher des lois
  Future<List<Law>> searchLaws(String query) async {
    try {
      if (query.isEmpty) return getLaws();
      
      final response = await _client
          .from('laws')
          .select()
          .or('title.ilike.%$query%,content.ilike.%$query%,category.ilike.%$query%')
          .order('lastUpdated', ascending: false);

      return _mapResponseToLaws(response);
    } catch (e) {
      throw Exception('Erreur lors de la recherche: $e');
    }
  }

  // Récupérer les lois par catégorie - CORRIGÉ
  Future<List<Law>> getLawsByCategory(String category) async {
    try {
      if (category == 'Tous') return getLaws();
      
      final response = await _client
          .from('laws')
          .select()
          .eq('category', category) // Supabase encode automatiquement les espaces
          .order('lastUpdated', ascending: false);

      return _mapResponseToLaws(response);
    } catch (e) {
      print('Erreur détaillée: $e');
      throw Exception('Erreur lors du filtrage par catégorie: $e');
    }
  }

  // Méthode helper pour mapper la réponse
  List<Law> _mapResponseToLaws(dynamic response) {
    if (response != null && response is List) {
      return response.map((lawData) => Law.fromJson({
        'id': lawData['id']?.toString() ?? '',
        'title': lawData['title']?.toString() ?? '',
        'category': lawData['category']?.toString() ?? '',
        'content': lawData['content']?.toString() ?? '',
        'pdfPath': lawData['pdfPath']?.toString() ?? '',
        'lastUpdated': lawData['lastUpdated']?.toString() ?? DateTime.now().toIso8601String(),
      })).toList();
    }
    return [];
  }
}