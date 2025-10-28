import 'package:flutter/material.dart';

class Constants {
  // Couleurs
  static const Color primaryColor = Color(0xFF1A237E);
  static const Color secondaryColor = Color(0xFF534BAE);
  static const Color accentColor = Color(0xFF7986CB);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color textColor = Color(0xFF333333);
  static const Color cardColor = Colors.white;
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color errorColor = Color(0xFFF44336);

  // Textes
  static const String appName = 'Assistant Juridique';
  static const String appDescription = 'Votre assistant juridique personnel';

  // Listes
  static const List<String> lawCategories = [
    'Droit Civil',
    'Droit Pénal',
    'Droit du Travail',
    'Droit Commercial',
    'Droit Familial',
    'Procédure Judiciaire'
  ];

  // Tailles
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double buttonHeight = 50.0;

  // Durées
  static const Duration animationDuration = Duration(milliseconds: 300);
}