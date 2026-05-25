import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'centre_interet.dart'; // Import Firestore

class SurveyPageSituation extends StatefulWidget {
  const SurveyPageSituation({super.key});

  @override
  State<SurveyPageSituation> createState() => _SurveyPageSituationState();
}

class _SurveyPageSituationState extends State<SurveyPageSituation> {
  String? selectedOption;

  // Fonction pour enregistrer la situation amoureuse dans Firestore
  Future<void> saveToFirestore(String situation) async {
    try {
      // Récupère l'utilisateur authentifié (si nécessaire)
      // Utilise 'user_id' ou FirebaseAuth pour obtenir l'ID de l'utilisateur
      String userId = 'user_id'; // Remplace par l'ID réel de l'utilisateur

      // Enregistre la situation amoureuse dans Firestore
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'situation_amoureuse': situation,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint("Situation amoureuse sauvegardée");
    } catch (e) {
      debugPrint("Erreur lors de l'enregistrement dans Firestore: $e");
    }
  }

  void selectOption(String option) {
    setState(() {
      selectedOption = option;
    });
  }

  void goToNextPage() {
    if (selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner une option avant de continuer."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Enregistrer la situation amoureuse sélectionnée dans Firestore
    saveToFirestore(selectedOption!);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InterestsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: goToNextPage,
            child: const Text(
              'Passer',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Quelle est ta situation amoureuse ?",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Tu pourras la modifier plus tard si tu veux.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 40),
                  CustomOption(
                    title: "Célibataire",
                    icon: Icons.person_outline,
                    value: "Célibataire",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                  const SizedBox(height: 20),
                  CustomOption(
                    title: "En couple",
                    icon: Icons.favorite_outline,
                    value: "En couple",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                  const SizedBox(height: 20),
                  CustomOption(
                    title: "C'est compliqué",
                    icon: Icons.question_mark_outlined,
                    value: "C'est compliqué",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                  const SizedBox(height: 20),
                  CustomOption(
                    title: "En relation libre",
                    icon: Icons.people_outline,
                    value: "En relation libre",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                  const SizedBox(height: 20),
                  CustomOption(
                    title: "Je préfère ne pas le dire",
                    icon: Icons.lock_outline,
                    value: "Je préfère ne pas le dire",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: goToNextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Suivant',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final String value;
  final String? groupValue;
  final Function(String) onChanged;

  const CustomOption({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    bool isSelected = value == groupValue;

    return GestureDetector(
      onTap: () {
        onChanged(value);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 30,
              color: Colors.black,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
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
              child: isSelected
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
    );
  }
}
