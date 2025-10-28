import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
// Ajouter l'import en haut du fichier
import 'package:assistant_juridique/utils/constants.dart';

class Helpers {
  // Formate une date de manière lisible
  static String formatMessageTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'À l\'instant';
    } else if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours} h';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} j';
    } else {
      return 'Le ${_formatDate(timestamp)}';
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Ouvre une URL ou un email
  static Future<void> launchContact(String contactInfo) async {
    final Uri telLaunchUri = Uri(
      scheme: 'tel',
      path: contactInfo,
    );
    
    if (await canLaunchUrl(telLaunchUri)) {
      await launchUrl(telLaunchUri);
    } else {
      throw 'Could not launch $contactInfo';
    }
  }

  // Ouvre une URL
  static Future<void> launchURL(String url) async {
    final Uri parsedUrl = Uri.parse(url);
    if (await canLaunchUrl(parsedUrl)) {
      await launchUrl(parsedUrl);
    } else {
      throw 'Could not launch $url';
    }
  }

  // Simulation simple de la logique RAG
  static String getRAGResponse(String userQuery, List<dynamic> relevantLaws) {
    if (relevantLaws.isEmpty) {
      return 'Je n\'ai pas trouvé de textes de loi pertinents pour votre question. Pouvez-vous reformuler ou préciser votre demande ?';
    }
    
    String response = 'D\'après mes recherches, voici les éléments pertinents :\n\n';
    for (var law in relevantLaws.take(2)) {
      response += '• **${law['title']}** : ${law['content'].substring(0, 150)}...\n\n';
    }
    response += '\n*Cette information est fournie à titre indicatif. Pour une consultation formelle, veuillez consulter un avocat.*';
    
    return response;
  }

  // Affiche un snackbar
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Constants.errorColor : Constants.successColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Valide une adresse email
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Valide un numéro de téléphone
  static bool isValidPhoneNumber(String phone) {
    return RegExp(r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$').hasMatch(phone);
  }
}