import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:assistant_juridique/models/law.dart';
import 'package:assistant_juridique/utils/constants.dart';
import 'package:assistant_juridique/services/supabase_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';

class LawProvider with ChangeNotifier {
  List<Law> _allLaws = [];
  List<Law> _filteredLaws = [];
  String _currentCategory = 'Tous';
  bool _isLoading = false;
  final SupabaseService _supabaseService = SupabaseService();

  List<Law> get filteredLaws => _filteredLaws;
  List<String> get categories => ['Tous', ...Constants.lawCategories];
  bool get isLoading => _isLoading;

  Future<void> loadLaws() async {
  _isLoading = true;
  notifyListeners();

  try {
    print('Chargement des lois depuis Supabase...');
    _allLaws = await _supabaseService.getLaws();
    
    // CORRECTION TEMPORAIRE : Forcer les URLs Supabase
    _allLaws = _allLaws.map((law) {
      // Remplace les chemins assets par de vraies URLs
      if (law.pdfPath.startsWith('assets/')) {
        final fileName = law.pdfPath.split('/').last;
        return Law(
          id: law.id,
          title: law.title,
          category: law.category,
          content: law.content,
          pdfPath: 'https://uvkqhvvlrwhrnnhsrmpb.supabase.co/storage/v1/object/public/laws/$fileName',
          lastUpdated: law.lastUpdated,
        );
      }
      return law;
    }).toList();
    
    print('${_allLaws.length} lois chargées depuis Supabase');
    _filteredLaws = _allLaws;
    
    _isLoading = false;
    notifyListeners();
  } catch (e) {
    print('Erreur chargement Supabase: $e');
    _isLoading = false;
    notifyListeners();
    // Utiliser des données avec de vraies URLs en fallback
    _loadLocalLawsWithRealUrls();
  }
}

void _loadLocalLawsWithRealUrls() {
  print('Utilisation des données avec URLs réelles');
  _allLaws = [
    Law(
      id: '1',
      title: 'Code Civil - Article 110',
      category: 'Droit Civil',
      content: 'Tout être humain jouit de la personnalité juridique...',
      pdfPath: 'https://uvkqhvvlrwhrnnhsrmpb.supabase.co/storage/v1/object/public/laws/code_civil_article_110.pdf',
      lastUpdated: DateTime(2024, 1, 15),
    ),
    Law(
      id: '2',
      title: 'Code du Travail - Article L1234-5',
      category: 'Droit du Travail',
      content: 'Le contrat de travail à durée indéterminée...',
      pdfPath: 'https://uvkqhvvlrwhrnnhsrmpb.supabase.co/storage/v1/object/public/laws/code_travail_article_L1234-5.pdf',
      lastUpdated: DateTime(2024, 3, 10),
    ),
    Law(
      id: '3',
      title: 'Code Pénal - Article 221-1',
      category: 'Droit Pénal',
      content: 'Le fait de donner volontairement la mort à autrui...',
      pdfPath: 'https://uvkqhvvlrwhrnnhsrmpb.supabase.co/storage/v1/object/public/laws/code_penal_article_221-1.pdf',
      lastUpdated: DateTime(2024, 2, 20),
    ),
  ];
  _filteredLaws = _allLaws;
  notifyListeners();
}
  Future<void> filterLawsByCategory(String category) async {
    _currentCategory = category;
    
    if (category == 'Tous') {
      _filteredLaws = _allLaws;
    } else {
      try {
        print('Filtrage par catégorie: $category');
        _filteredLaws = await _supabaseService.getLawsByCategory(category);
        print('${_filteredLaws.length} lois trouvées pour $category');
      } catch (e) {
        print('Erreur filtrage Supabase: $e');
        // Fallback local
        _filteredLaws = _allLaws.where((law) => law.category == category).toList();
      }
    }
    notifyListeners();
  }

  Future<void> searchLaws(String query) async {
    if (query.isEmpty) {
      await filterLawsByCategory(_currentCategory);
      return;
    }
    
    try {
      _filteredLaws = await _supabaseService.searchLaws(query);
    } catch (e) {
      print('Erreur recherche Supabase: $e');
      // Fallback local
      final lowerCaseQuery = query.toLowerCase();
      _filteredLaws = _allLaws.where((law) =>
          law.title.toLowerCase().contains(lowerCaseQuery) ||
          law.content.toLowerCase().contains(lowerCaseQuery) ||
          law.category.toLowerCase().contains(lowerCaseQuery)).toList();
    }
    notifyListeners();
  }

  List<Law> getLawsByCategory(String category) {
    return _allLaws.where((law) => law.category == category).toList();
  }

 Future<void> downloadLawPdf(Law law) async {
  try {
    print('=== DÉBUT TÉLÉCHARGEMENT ===');
    print('Loi: ${law.title}');
    print('URL PDF: ${law.pdfPath}');
    
    if (law.pdfPath.startsWith('http')) {
      await _downloadFromUrl(law);
    } else {
      // Si c'est encore un asset, essayer de construire l'URL
      final fileName = law.pdfPath.split('/').last;
      final supabaseUrl = 'https://uvkqhvvlrwhrnnhsrmpb.supabase.co/storage/v1/object/public/laws/$fileName';
      print('Conversion asset vers URL: $supabaseUrl');
      
      final tempLaw = Law(
        id: law.id,
        title: law.title,
        category: law.category,
        content: law.content,
        pdfPath: supabaseUrl,
        lastUpdated: law.lastUpdated,
      );
      
      await _downloadFromUrl(tempLaw);
    }
  } catch (e) {
    print('❌ ERREUR TÉLÉCHARGEMENT: $e');
    rethrow;
  }
}

Future<void> _downloadFromUrl(Law law) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = _getFileNameFromUrl(law.pdfPath);
    final filePath = '${directory.path}/$fileName';
    
    print('📁 Dossier: $directory');
    print('📄 Fichier: $fileName');
    print('📍 Chemin complet: $filePath');

    // Vérifier si le fichier existe déjà
    final file = File(filePath);
    if (await file.exists()) {
      print('✅ Fichier existe déjà, ouverture...');
      await OpenFile.open(filePath);
      return;
    }

    print('⬇️  Téléchargement depuis: ${law.pdfPath}');
    final response = await http.get(Uri.parse(law.pdfPath));
    
    print('📊 Statut HTTP: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      print('💾 Sauvegarde du fichier...');
      await file.writeAsBytes(response.bodyBytes);
      print('✅ Fichier sauvegardé: $filePath');
      
      print('🔓 Ouverture du fichier...');
      final result = await OpenFile.open(filePath);
      print('📱 Résultat: ${result.message}');
    } else {
      throw Exception('❌ Erreur HTTP ${response.statusCode}');
    }
  } catch (e) {
    print('❌ Erreur dans _downloadFromUrl: $e');
    rethrow;
  }
}

  Future<void> _openAssetFile(Law law) async {
    // Pour les assets, on ne peut pas les télécharger mais on peut afficher un message
    throw Exception('Ce PDF est un fichier local. Le téléchargement n\'est pas disponible.');
  }

  String _getFileNameFromUrl(String url) {
    final uri = Uri.parse(url);
    return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : 'document.pdf';
  }
}