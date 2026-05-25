import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'niveau_etudes.dart'; // Import de l'écran EducationLevelScreen
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();  // Initialisation de Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Flutter',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const AboutYouScreen(), // Lancer l'écran AboutYouScreen en premier
    );
  }
}

class AboutYouScreen extends StatefulWidget {
  const AboutYouScreen({super.key});

  @override
  State<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends State<AboutYouScreen> {
  final TextEditingController _controller = TextEditingController();
  static const int maxLength = 500;

  // Fonction pour enregistrer les données de l'utilisateur dans Firestore
  Future<void> _saveUserData() async {
    String description = _controller.text.trim();

    if (description.isNotEmpty) {
      try {
        // Ici, nous utilisons un ID utilisateur fictif (à remplacer par un ID utilisateur authentifié)
        String userId = 'user_id'; // À remplacer par l'ID utilisateur réel
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'description': description,
        }, SetOptions(merge: true)); // Utilisation de "merge" pour ne pas écraser les données existantes
        if (kDebugMode) {
          if (kDebugMode) {
            print("Données sauvegardées dans Firestore");
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur lors de l'enregistrement des données : $e");
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              // Passer directement au niveau d'études
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EducationLevelScreen()),
              );
            },
            child: const Text(
              'Passer',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Parles nous un peu de toi !',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _controller,
              maxLength: maxLength,
              maxLines: null,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'On veut tout savoir',
                hintStyle: const TextStyle(color: Colors.black45),
                counterText: '',
                filled: true,
                fillColor: Colors.grey[200],
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black),
                ),
              ),
              onChanged: (_) => setState(() {}), // Met à jour le compteur en temps réel
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${maxLength - _controller.text.length} caractères',
                style: const TextStyle(color: Colors.black),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FloatingActionButton(
                  heroTag: 'back',
                  backgroundColor: Colors.black,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                FloatingActionButton(
                  heroTag: 'next',
                  backgroundColor: Colors.black,
                  onPressed: () async {
                    if (_controller.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Veuillez écrire quelque chose avant de continuer.'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } else {
                      // Enregistrer les données dans Firestore avant de passer à l'écran suivant
                      await _saveUserData();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EducationLevelScreen()),
                      );
                    }
                  },
                  child: const Icon(Icons.arrow_forward, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
