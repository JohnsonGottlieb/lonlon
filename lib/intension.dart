import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notifications.dart';

class IntentionsScreen extends StatefulWidget {
  const IntentionsScreen({super.key});

  @override
  State<IntentionsScreen> createState() => _IntentionsScreenState();
}

class _IntentionsScreenState extends State<IntentionsScreen> {
  String? selectedOption;

  // Méthode pour sélectionner une option
  void selectOption(String option) {
    setState(() {
      selectedOption = option;
    });
  }

  // Méthode pour enregistrer la sélection dans Firestore
  Future<void> _saveIntentionsToFirestore(String option) async {
    try {
      // Obtenez l'utilisateur actuel
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Enregistrer l'intention sélectionnée dans Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'intentions': option,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de l\'enregistrement dans Firestore: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Que veux-tu ?",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Tu pourras modifier tes intentions à tout moment.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 40),
                  CustomOption(
                    title: "Des rencontres",
                    subtitle: "J’ai envie d’avoir des dates et de passer de bons moments.",
                    icon: Icons.local_cafe,
                    value: "rencontres",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                  const SizedBox(height: 20),
                  CustomOption(
                    title: "Discuter",
                    subtitle: "J’ai envie de faire de nouvelles connaissances, on verra bien.",
                    icon: Icons.chat,
                    value: "discuter",
                    groupValue: selectedOption,
                    onChanged: selectOption,
                  ),
                  const SizedBox(height: 20),
                  CustomOption(
                    title: "Une histoire sérieuse",
                    subtitle: "J’ai envie d’une relation à long terme.",
                    icon: Icons.favorite,
                    value: "serieuse",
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
                  onPressed: selectedOption == null
                      ? null // Désactive le bouton si aucune option n'est sélectionnée
                      : () async {
                    // Sauvegarder l'intention dans Firestore
                    await _saveIntentionsToFirestore(selectedOption!);

                    // Naviguer vers NotificationsScreen lorsque l'utilisateur clique sur "Suivant"
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selectedOption == null ? Colors.grey : Colors.redAccent,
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
  final String subtitle;
  final IconData icon;
  final String value;
  final String? groupValue;
  final Function(String) onChanged;

  const CustomOption({
    super.key,
    required this.title,
    required this.subtitle,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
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
