import 'package:flutter/material.dart';
import 'package:assistant_juridique/utils/constants.dart';
import 'package:assistant_juridique/widgets/lawyer_card.dart';

class LawyersScreen extends StatelessWidget {
  const LawyersScreen({super.key});

  final List<Map<String, dynamic>> _lawyers = const [
    {
      'id': '1',
      'name': 'Maître Jean Dupont',
      'specialty': 'Droit Civil - Famille',
      'contact': '+257 75 123 456',
      'rating': 4.8,
      'experience': '15 ans d\'expérience',
      'languages': 'Français, Anglais, Kirundi',
      'location': 'Bujumbura',
    },
    {
      'id': '2',
      'name': 'Maître Marie Kanyana',
      'specialty': 'Droit du Travail',
      'contact': '+257 79 987 654',
      'rating': 4.5,
      'experience': '12 ans d\'expérience',
      'languages': 'Français, Kirundi',
      'location': 'Gitega',
    },
    {
      'id': '3',
      'name': 'Maître Pierre Ndayishimiye',
      'specialty': 'Droit Commercial',
      'contact': '+257 76 555 888',
      'rating': 4.9,
      'experience': '20 ans d\'expérience',
      'languages': 'Français, Anglais, Swahili',
      'location': 'Ngozi',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avocats Spécialisés'),
        backgroundColor: Constants.primaryColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _lawyers.length,
        itemBuilder: (context, index) {
          final lawyer = _lawyers[index];
          return LawyerCard(
            name: lawyer['name'],
            specialty: lawyer['specialty'],
            contact: lawyer['contact'],
            rating: lawyer['rating'],
            experience: lawyer['experience'],
            languages: lawyer['languages'],
            location: lawyer['location'],
            onContact: () {
              _contactLawyer(lawyer['contact']);
            },
          );
        },
      ),
    );
  }

  void _contactLawyer(String contact) {
    // Implémenter la logique de contact
    print('Contacting lawyer: $contact');
  }
}