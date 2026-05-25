import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 👈 Firestore
import 'animal.dart';

class AstroSignScreen extends StatefulWidget {
  const AstroSignScreen({super.key});

  @override
  AstroSignScreenState createState() => AstroSignScreenState();
}

class AstroSignScreenState extends State<AstroSignScreen> {
  int? _selectedIndex;

  final List<String> signs = [
    "Bélier", "Taureau", "Gémeaux", "Cancer", "Lion", "Vierge",
    "Balance", "Scorpion", "Sagittaire", "Capricorne", "Verseau", "Poissons",
  ];

  // 🔐 À remplacer par FirebaseAuth.instance.currentUser!.uid si login actif
  final String userId = 'user_id';

  Future<void> _saveSignToFirestore() async {
    if (_selectedIndex != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'astro_sign': signs[_selectedIndex!],
        }, SetOptions(merge: true)); // 🔄 merge pour ne pas écraser les autres données
        if (kDebugMode) {
          print("Signe astrologique enregistré !");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur lors de l'enregistrement du signe : $e");
        }
      }
    }
  }

  void _goToNextPage() async {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner un signe astrologique."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    await _saveSignToFirestore(); // 👈 Sauvegarde dans Firestore

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnimalQuestionPage()),
    );
  }

  void _skipQuestion() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnimalQuestionPage()),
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    "Quel est ton signe astrologique ?",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(signs.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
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
                            Text(
                              signs[index],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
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
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, size: 30),
                  onPressed: _goToPreviousPage,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward, size: 30),
                  onPressed: _goToNextPage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
