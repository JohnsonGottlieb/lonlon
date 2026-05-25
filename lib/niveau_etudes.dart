import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'boire.dart'; // Assurez-vous que ce fichier existe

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
      home: const EducationLevelScreen(),
    );
  }
}

class EducationLevelScreen extends StatefulWidget {
  const EducationLevelScreen({super.key});

  @override
  State<EducationLevelScreen> createState() => _EducationLevelScreenState();
}

class _EducationLevelScreenState extends State<EducationLevelScreen> {
  String? _selectedLevel;

  final List<String> _levels = [
    'Lycée',
    'Diplôme universitaire',
    'Ecole supérieure',
    'Fac',
    'Niveau bac',
    'Je préfère ne pas le dire',
  ];

  // Fonction pour enregistrer le niveau d'études dans Firestore
  Future<void> _saveEducationLevel() async {
    if (_selectedLevel != null) {
      try {
        // Utilisation d'un ID utilisateur fictif (remplacez par l'ID utilisateur Firebase)
        String userId = 'user_id';  // Remplacez par l'ID réel après l'authentification
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'education_level': _selectedLevel,
        }, SetOptions(merge: true)); // Merge pour ne pas écraser d'autres données
        if (kDebugMode) {
          if (kDebugMode) {
            print("Niveau d'études sauvegardé dans Firestore");
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur lors de l'enregistrement du niveau d'études : $e");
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DrinkQuestionScreen()),
              );
            },
            child: const Text(
              'Ignorer',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Quel est ton niveau d\'études ?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView.separated(
                itemCount: _levels.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  String level = _levels[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedLevel = level;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(30),
                        border: _selectedLevel == level
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            level,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black,
                                width: 2,
                              ),
                            ),
                            child: _selectedLevel == level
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
            Row(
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
                  onPressed: () async {
                    if (_selectedLevel == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Veuillez sélectionner un niveau d\'études.'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } else {
                      // Enregistrer le niveau d'études dans Firestore
                      await _saveEducationLevel();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DrinkQuestionScreen()),
                      );
                    }
                  },
                  backgroundColor: Colors.black,
                  child: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
      backgroundColor: Colors.white,
    );
  }
}
