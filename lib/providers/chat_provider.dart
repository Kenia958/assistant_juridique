import 'package:flutter/foundation.dart';
import 'package:assistant_juridique/models/message.dart';
import 'package:assistant_juridique/services/api_service.dart'; // Import du nouveau service

class ChatProvider with ChangeNotifier {
  List<Message> _messages = [];
  bool _isProcessing = false;
  String? _currentConversationId;

  List<Message> get messages => _messages;
  bool get isProcessing => _isProcessing;

  void addMessage(Message newMessage) {
    _messages.add(newMessage);
    notifyListeners();
  }

  void clearMessages() {
    _messages.clear();
    _currentConversationId = null;
    notifyListeners();
  }

  void setProcessing(bool processing) {
    _isProcessing = processing;
    notifyListeners();
  }

  // ✅ NOUVELLE MÉTHODE : Envoyer message à l'API RAG
  Future<void> sendMessageToRAG(String text) async {
    if (text.trim().isEmpty) return;

    // Ajouter message utilisateur
    addMessage(Message(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));

    setProcessing(true);

    try {
      // Appeler l'API FastAPI
      final response = await ApiService.askQuestion(
        question: text,
        conversationId: _currentConversationId,
      );

      // Mettre à jour l'ID de conversation
      _currentConversationId = response['conversation_id'];

      // Ajouter la réponse du RAG
      addMessage(Message(
        text: response['answer'],
        isUser: false,
        timestamp: DateTime.now(),
      ));

    } catch (e) {
      // En cas d'erreur, réponse de secours
      addMessage(Message(
        text: 'Je rencontre une difficulté technique. '
              'Voici une information générale : ${_getFallbackResponse(text)}',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } finally {
      setProcessing(false);
    }
  }

  String _getFallbackResponse(String userMessage) {
    userMessage = userMessage.toLowerCase();
    
    if (userMessage.contains('salaire') || userMessage.contains('paiement')) {
      return 'L\'employeur doit verser le salaire au moins une fois par mois (Article L3242-1 du Code du travail).';
    } else if (userMessage.contains('divorce')) {
      return 'Le divorce peut donner droit à une prestation compensatoire (Article 254 du Code civil).';
    } else if (userMessage.contains('période d\'essai') || userMessage.contains('essai')) {
      return 'La période d\'essai ne peut être renouvelée qu\'une seule fois (Article L1221-19 du Code du travail).';
    }
    
    return 'Consultez le Code du travail ou le Code civil pour plus d\'informations.';
  }

  // ✅ Conservez vos méthodes de flow existantes si besoin
  void startFlow(String flowName, {Map<String, dynamic>? initialData}) {
    // Votre logique de flow existante...
    // Vous pouvez choisir d'utiliser l'API RAG ou garder la logique locale
    final flowMessage = _getFirstFlowQuestion(flowName);
    addMessage(Message(
      text: flowMessage,
      isUser: false,
      timestamp: DateTime.now(),
      messageType: 'flow',
    ));
  }

  String _getFirstFlowQuestion(String flowName) {
    // Votre logique existante...
    switch (flowName) {
      case 'divorce':
        return 'Pour commencer la procédure de divorce, avez-vous des enfants mineurs ? (oui/non)';
      // ... autres flows
      default:
        return 'Comment puis-je vous aider avec cette procédure ?';
    }
  }
}