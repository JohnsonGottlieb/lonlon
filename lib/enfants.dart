import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 👈 Import Firestore
import 'introverti_extraverti.dart';

class EnfantsQuestionScreen extends StatefulWidget {
  const EnfantsQuestionScreen({super.key});

  @override
  EnfantsQuestionScreenState createState() => EnfantsQuestionScreenState();
}

class EnfantsQuestionScreenState extends State<EnfantsQuestionScreen> {
  int? _selectedIndex;

  final List<String> options = [
    "J’aimerais en avoir un jour",
    "J’en veux rapidement",
    "Je ne veux pas d’enfants",
    "J’en ai déjà",
    "Je préfère ne pas le dire",
  ];

  // 👇 À remplacer par le vrai ID utilisateur Firebase Auth
  final String userId = 'user_id';

  Future<void> _saveAnswerToFirestore() async {
    if (_selectedIndex != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'children_answer': options[_selectedIndex!],
        }, SetOptions(merge: true));
        if (kDebugMode) {
          print("Réponse enfants enregistrée.");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur Firestore : $e");
        }
      }
    }
  }

  void _goToNextPage() async {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une option avant de continuer.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    await _saveAnswerToFirestore(); // 👈 Enregistrement Firestore

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const IntroExtravertiScreen()),
    );
  }

  void _goToPreviousPage() {
    Navigator.pop(context);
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const IntroExtravertiScreen()),
              );
            },
            child: const Text(
              'Passer',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              const SizedBox(height: 10),
              const Text(
                "Veux-tu des enfants ?",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              ...List.generate(options.length, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              options[index],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: _selectedIndex == index
                                ? Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FloatingActionButton(
                  onPressed: _goToPreviousPage,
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
          ),
        ],
      ),
    );
  }
}
