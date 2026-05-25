import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lonlon/photos.dart'; // Vérifie que ce fichier existe bien
import 'package:cloud_firestore/cloud_firestore.dart'; // 👈 Firestore

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    home: AnimalQuestionPage(),
  ));
}

class AnimalQuestionPage extends StatefulWidget {
  const AnimalQuestionPage({super.key});

  @override
  AnimalQuestionPageState createState() => AnimalQuestionPageState();
}

class AnimalQuestionPageState extends State<AnimalQuestionPage> {
  String? selectedOption;

  final List<String> options = [
    'Chat(s)',
    'Chien(s)',
    'Chats et chiens',
    'Poisson',
    'Autres',
    'Pas d’animaux',
    'Je préfère ne pas le dire',
  ];

  // 🔐 À remplacer par FirebaseAuth.instance.currentUser!.uid si Auth activé
  final String userId = 'user_id';

  Future<void> _saveAnimalPreferenceToFirestore() async {
    if (selectedOption != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'pets': selectedOption,
        }, SetOptions(merge: true)); // merge pour ne pas écraser d'autres champs
        if (kDebugMode) {
          print("Préférence animaux enregistrée !");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Erreur Firestore : $e");
        }
      }
    }
  }

  void _goToNextPage() async {
    if (selectedOption != null) {
      await _saveAnimalPreferenceToFirestore(); // 👈 Sauvegarde
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ChoosePhotosScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner une option."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _skipQuestion() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChoosePhotosScreen()),
    );
  }

  void _goBack() {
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
            onPressed: _skipQuestion,
            child: const Text(
              'Passer',
              style: TextStyle(color: Colors.black),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'As-tu des animaux de compagnie ?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...options.map((option) => Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(30),
              ),
              child: RadioListTile<String>(
                title: Text(option),
                value: option,
                groupValue: selectedOption,
                onChanged: (value) {
                  setState(() {
                    selectedOption = value;
                  });
                },
                controlAffinity: ListTileControlAffinity.trailing,
                activeColor: Colors.black,
              ),
            )),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, size: 30),
                  onPressed: _goBack,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward, size: 30),
                  onPressed: _goToNextPage,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
