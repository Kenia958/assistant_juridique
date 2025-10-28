import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:assistant_juridique/screens/home_screen.dart';
import 'package:assistant_juridique/screens/login_screen.dart';
import 'package:assistant_juridique/services/auth_service.dart';
import 'package:assistant_juridique/utils/supabase_config.dart';
import 'package:assistant_juridique/providers/chat_provider.dart';
import 'package:assistant_juridique/providers/law_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthState;

void main() async {
  // Assurer l'initialisation des widgets Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialiser Supabase avec gestion d'erreur
    await SupabaseConfig.initialize();
    print('Supabase initialisé avec succès');
  } catch (e) {
    print('Erreur lors de l\'initialisation de Supabase: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => LawProvider()..loadLaws()),
      ],
      child: MaterialApp(
        title: 'Assistant Juridique',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'Roboto',
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthService.authStateChanges,
      builder: (context, snapshot) {
        // Vérifier si l'utilisateur est connecté ET email vérifié
        if (AuthService.isLoggedIn && AuthService.isEmailVerified) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}