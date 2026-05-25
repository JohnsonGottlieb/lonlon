import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Importer Firestore
import 'package:firebase_auth/firebase_auth.dart'; // Importer Firebase Auth
import 'package:lonlon/situation.dart'; // Page suivante après l'orientation sexuelle

class SurveyPageOrientation extends StatefulWidget {
  const SurveyPageOrientation({super.key});

  @override
  State<SurveyPageOrientation> createState() => _SurveyPageOrientationState();
}

class _SurveyPageOrientationState extends State<SurveyPageOrientation> {
  String? selectedOption;

  void selectOption(String option) {
    setState(() {
      selectedOption = option;
    });
  }

  // Fonction pour enregistrer l'orientation sexuelle dans Firestore
  Future<void> _saveOrientationToFirestore(String orientation) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Sauvegarde de l'orientation sexuelle dans Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'sexual_orientation': orientation,
        }, SetOptions(merge: true)); // merge: true pour ne pas écraser les autres champs
        debugPrint("Orientation sexuelle sauvegardée dans Firestore");
      }
    } catch (e) {
      debugPrint("Erreur lors de la sauvegarde de l'orientation : $e");
    }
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

    // Enregistrer l'orientation sélectionnée avant de passer à la page suivante
    _saveOrientationToFirestore(selectedOption!);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SurveyPageSituation(),
      ),
    );
  }

  void goBack() {
    Navigator.pop(context);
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
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
                child: ListView(
                  children: [
                    const Text(
                      "Quelle est ton orientation sexuelle ?",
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
                      title: "Hétéro",
                      icon: Icons.favorite_outline,
                      value: "Hétéro",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Gay",
                      icon: Icons.male,
                      value: "Gay",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Lesbienne",
                      icon: Icons.female,
                      value: "Lesbienne",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Bisexuel(le)",
                      icon: Icons.transgender,
                      value: "Bisexuel(le)",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Asexuel(le)",
                      icon: Icons.block,
                      value: "Asexuel(le)",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Demisexuel(le)",
                      icon: Icons.favorite,
                      value: "Demisexuel(le)",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Pansexuel(le)",
                      icon: Icons.wb_auto,
                      value: "Pansexuel(le)",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Queer",
                      icon: Icons.wb_iridescent,
                      value: "Queer",
                      groupValue: selectedOption,
                      onChanged: selectOption,
                    ),
                    const SizedBox(height: 20),
                    CustomOption(
                      title: "Je me cherche",
                      icon: Icons.search,
                      value: "Je me cherche",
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
                    const SizedBox(height: 80), // pour laisser de la place aux icônes en bas
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FloatingActionButton(
                    heroTag: "backButton",
                    backgroundColor: Colors.grey[300],
                    onPressed: goBack,
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                    ),
                  ),
                  FloatingActionButton(
                    heroTag: "nextButton",
                    backgroundColor: Colors.redAccent,
                    onPressed: goToNextPage,
                    child: const Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                    ),
                  ),
                ],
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
