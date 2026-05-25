import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 👈 Firestore
import 'astrologique.dart';

class IntroExtravertiScreen extends StatefulWidget {
  const IntroExtravertiScreen({super.key});

  @override
  IntroExtravertiScreenState createState() => IntroExtravertiScreenState();
}

class IntroExtravertiScreenState extends State<IntroExtravertiScreen> {
  int? _selectedIndex;

  final List<String> options = [
    "Introverti",
    "Extraverti",
    "Un peu des deux",
    "Je préfère ne pas le dire",
  ];

  // 🔐 À remplacer dynamiquement par FirebaseAuth.instance.currentUser!.uid
  final String userId = 'user_id';

  Future<void> _saveAnswerToFirestore() async {
    if (_selectedIndex != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'personality_type': options[_selectedIndex!],
        }, SetOptions(merge: true)); // merge pour ne pas écraser les autres données
        if (kDebugMode) {
          print("Réponse personnalité enregistrée.");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur lors de l'enregistrement Firestore : $e");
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

    await _saveAnswerToFirestore(); // 👈 Enregistre dans Firestore

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AstroSignScreen()),
    );
  }

  void _skipQuestion() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AstroSignScreen()),
    );
  }

  void _goToPreviousPage() {
    Navigator.pop(context);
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
            onPressed: _skipQuestion,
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
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Es-tu plutôt introverti ou extraverti ?",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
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
