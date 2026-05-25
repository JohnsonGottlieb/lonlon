import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Assure-toi que ce fichier existe
import 'connection.dart'; // Assure-toi que ce fichier existe également

void main() async {
  // Assure-toi que les widgets sont initialisés avant d'appeler Firebase.initializeApp()
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform, // Assure-toi que le fichier firebase_options.dart est généré
    );
    runApp(const MyApp());
  } catch (e) {
    // Si l'initialisation échoue, tu peux afficher une erreur
    if (kDebugMode) {
      print("Erreur lors de l'initialisation de Firebase : $e");
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WelcomeScreen(),
    );
  }
}
