import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'fumer.dart'; // Assurez-vous que ce fichier existe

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
      home: const DrinkQuestionScreen(),
    );
  }
}

class DrinkQuestionScreen extends StatefulWidget {
  const DrinkQuestionScreen({super.key});

  @override
  State<DrinkQuestionScreen> createState() => _DrinkQuestionScreenState();
}

class _DrinkQuestionScreenState extends State<DrinkQuestionScreen> {
  String? _selectedAnswer;

  final List<String> _answers = [
    'À l’occasion',
    'Jamais',
    'Souvent',
    'Non, je suis sobre',
    'Je préfère ne pas le dire',
  ];

  // Fonction pour enregistrer la réponse dans Firestore
  Future<void> _saveAnswer() async {
    if (_selectedAnswer != null) {
      try {
        // Remplacer 'user_id' par l'ID réel de l'utilisateur après l'authentification
        String userId = 'user_id';  // Remplacez par l'ID de l'utilisateur authentifié
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'drink_answer': _selectedAnswer,
        }, SetOptions(merge: true)); // Utiliser merge pour ne pas écraser d'autres données
        if (kDebugMode) {
          if (kDebugMode) {
            if (kDebugMode) {
              if (kDebugMode) {
                print("Réponse enregistrée dans Firestore");
              }
            }
          }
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
    if (_selectedAnswer == null) {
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
      MaterialPageRoute(builder: (context) => const SmokingQuestionPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SmokingQuestionPage()),
              );
            },
            child: const Text(
              'Passer',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Est-ce que tu bois ?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: ListView.separated(
                itemCount: _answers.length,
                separatorBuilder: (context, index) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  String answer = _answers[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAnswer = answer;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(40),
                        border: _selectedAnswer == answer
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            answer,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 2,
                              ),
                            ),
                            child: _selectedAnswer == answer
                                ? Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black,
                                ),
                              ),
                            )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FloatingActionButton(
            onPressed: () {
              Navigator.pop(context);
            },
            backgroundColor: Colors.black,
            child: const Icon(Icons.arrow_back),
          ),
          FloatingActionButton(
            onPressed: _goToNextPage,
            backgroundColor: Colors.black,
            child: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }
}
