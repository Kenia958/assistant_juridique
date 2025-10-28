import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:assistant_juridique/providers/chat_provider.dart';
import 'package:assistant_juridique/widgets/message_bubble.dart';
import 'package:assistant_juridique/models/message.dart';
// Ajouter l'import en haut du fichier
import 'package:assistant_juridique/utils/constants.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chatbot Juridique'),
        backgroundColor: Constants.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => chatProvider.clearMessages(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: chatProvider.messages.length,
              itemBuilder: (ctx, index) {
                final message = chatProvider.messages[index];
                return MessageBubble(message: message);
              },
            ),
          ),
          _buildInputField(chatProvider),
        ],
      ),
    );
  }

  Widget _buildInputField(ChatProvider chatProvider) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Posez votre question juridique...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onSubmitted: (text) => _sendMessage(chatProvider, text),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Constants.primaryColor,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () => _sendMessage(chatProvider, _messageController.text),
            ),
          ),
        ],
      ),
    );
  }

void _sendMessage(ChatProvider chatProvider, String text) {
  if (text.trim().isEmpty || chatProvider.isProcessing) return;

  _messageController.clear();

  // ✅ UTILISEZ LA NOUVELLE MÉTHODE qui appelle l'API RAG
  chatProvider.sendMessageToRAG(text);
  
  _scrollToBottom();
}

  String _getBotResponse(String userMessage) {
    userMessage = userMessage.toLowerCase();
    
    if (userMessage.contains('bonjour') || userMessage.contains('salut')) {
      return 'Bonjour ! Je suis votre assistant juridique. Comment puis-je vous aider aujourd\'hui ?';
    } else if (userMessage.contains('travail') || userMessage.contains('employeur')) {
      return 'Pour les questions de droit du travail, je peux vous orienter vers les textes de loi appropriés. Souhaitez-vous des informations sur les contrats, les licenciements ou autre chose ?';
    } else if (userMessage.contains('contrat')) {
      return 'Les contrats de travail sont régis par le Code du travail. Je peux vous aider à comprendre les différents types de contrats et vos droits.';
    } else if (userMessage.contains('merci')) {
      return 'Je vous en prie ! N\'hésitez pas si vous avez d\'autres questions.';
    }
    
    return 'Je suis votre assistant juridique. Je peux vous aider avec des questions sur le divorce, le droit du travail, ou d\'autres sujets juridiques. Posez-moi votre question !';
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}