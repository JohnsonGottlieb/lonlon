import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enfants.dart'; // 👈 Assure-toi que ce fichier existe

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
      debugShowCheckedModeBanner: false,
      home: const SmokingQuestionPage(),
    );
  }
}

class SmokingQuestionPage extends StatefulWidget {
  const SmokingQuestionPage({super.key});

  @override
  SmokingQuestionPageState createState() => SmokingQuestionPageState();
}

class SmokingQuestionPageState extends State<SmokingQuestionPage> {
  String? _selectedOption;

  // Fonction pour enregistrer la réponse dans Firestore
  Future<void> _saveAnswer() async {
    if (_selectedOption != null) {
      try {
        // Remplacer 'user_id' par l'ID réel de l'utilisateur après l'authentification
        String userId = 'user_id';  // Remplacez par l'ID de l'utilisateur authentifié
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'smoking_answer': _selectedOption,
        }, SetOptions(merge: true)); // Utiliser merge pour ne pas écraser d'autres données
        if (kDebugMode) {
          print("Réponse enregistrée dans Firestore");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur lors de l'enregistrement de la réponse : $e");
        }
      }
    }
  }

  // Fonction pour aller à la page suivante
  void _goToNextPage() async {
    if (_selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une option.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Enregistrer la réponse dans Firestore avant de passer à la page suivante
    await _saveAnswer();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EnfantsQuestionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EnfantsQuestionScreen()),
              );
            },
            child: const Text(
              'Passer',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                'Est-ce que tu fumes ?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              _buildOption('Oui'),
              _buildOption('Non'),
              _buildOption('Parfois'),
              _buildOption('Je préfère ne pas le dire'),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _navigationButton(Icons.arrow_back, () {
                    Navigator.pop(context);
                  }),
                  _navigationButton(Icons.arrow_forward, _goToNextPage),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pour afficher chaque option sous forme de RadioListTile
  Widget _buildOption(String option) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(30),
        border: _selectedOption == option
            ? Border.all(color: Colors.black, width: 2)
            : null,
      ),
      child: RadioListTile<String>(
        title: Text(
          option,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        value: option,
        groupValue: _selectedOption,
        onChanged: (value) {
          setState(() {
            _selectedOption = value;
          });
        },
        activeColor: Colors.black,
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }

  // Widget pour les boutons de navigation
  Widget _navigationButton(IconData icon, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(12),
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
