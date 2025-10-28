import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:assistant_juridique/providers/law_provider.dart';
import 'package:assistant_juridique/widgets/law_card.dart';
import 'package:assistant_juridique/utils/constants.dart';
import 'package:assistant_juridique/models/law.dart';

class LawsScreen extends StatefulWidget {
  const LawsScreen({super.key});

  @override
  State<LawsScreen> createState() => _LawsScreenState();
}

class _LawsScreenState extends State<LawsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late LawProvider _lawProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _lawProvider = Provider.of<LawProvider>(context, listen: false);
      _lawProvider.loadLaws();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Textes de Lois'),
        backgroundColor: Constants.primaryColor,
      ),
      body: Consumer<LawProvider>(
        builder: (context, lawProvider, child) {
          if (lawProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Barre de recherche
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher une loi...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        lawProvider.searchLaws('');
                      },
                    ),
                  ),
                  onChanged: (value) => lawProvider.searchLaws(value),
                ),
              ),

              // Filtres par catégorie
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: lawProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = lawProvider.categories[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: FilterChip(
                        label: Text(category),
                        selected: lawProvider.filteredLaws == lawProvider.getLawsByCategory(category),
                        onSelected: (_) => lawProvider.filterLawsByCategory(category),
                      ),
                    );
                  },
                ),
              ),

              // Liste des lois
              Expanded(
                child: lawProvider.filteredLaws.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucune loi trouvée',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: lawProvider.filteredLaws.length,
                        itemBuilder: (context, index) {
                          final law = lawProvider.filteredLaws[index];
                          return LawCard(
                            law: law,
                            onTap: () {
                              _showLawDetails(context, law);
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLawDetails(BuildContext context, Law law) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(law.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                label: Text(
                  law.category,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: Constants.primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                law.content,
                textAlign: TextAlign.justify,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'Document PDF disponible',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              // Action pour télécharger le PDF
              _downloadLawPdf(law);
            },
            child: const Text('Télécharger PDF'),
          ),
        ],
      ),
    );
  }

  void _downloadLawPdf(Law law) {
    // Implémenter la logique de téléchargement
    print('Téléchargement du PDF: ${law.pdfPath}');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}