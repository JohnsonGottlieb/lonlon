import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'intension.dart'; // Import de l’écran suivant

class ProfileSelectionScreen extends StatefulWidget {
  const ProfileSelectionScreen({super.key});

  @override
  State<ProfileSelectionScreen> createState() => _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState extends State<ProfileSelectionScreen> {
  String? selectedProfile;

  // Méthode pour sélectionner un profil
  void selectProfile(String profile) {
    setState(() {
      selectedProfile = profile;
    });
  }

  // Méthode pour enregistrer la sélection du profil dans Firestore
  Future<void> _saveProfileToFirestore(String profile) async {
    try {
      // Obtenez l'utilisateur actuel
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Enregistrer la sélection du profil dans Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'profile_preference': profile,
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
                    "Quels profils\nsouhaites-tu voir ?",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Nous voulons nous assurer de trouver\nles bonnes personnes pour toi. Tu\npourras toujours modifier ta réponse\nplus tard.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 40),
                  CustomRadioButton(
                    text: "Je souhaite voir les profils d’hommes",
                    value: "hommes",
                    groupValue: selectedProfile,
                    onChanged: selectProfile,
                  ),
                  const SizedBox(height: 20),
                  CustomRadioButton(
                    text: "Je souhaite voir les profils de femmes",
                    value: "femmes",
                    groupValue: selectedProfile,
                    onChanged: selectProfile,
                  ),
                  const SizedBox(height: 20),
                  CustomRadioButton(
                    text: "Je souhaite voir tout le monde",
                    value: "tout",
                    groupValue: selectedProfile,
                    onChanged: selectProfile,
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
                  onPressed: () {
                    if (selectedProfile != null) {
                      // Sauvegarder la sélection du profil dans Firestore
                      _saveProfileToFirestore(selectedProfile!);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const IntentionsScreen(),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Merci de sélectionner une option."),
                        ),
                      );
                    }
                  },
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

class CustomRadioButton extends StatelessWidget {
  final String text;
  final String value;
  final String? groupValue;
  final Function(String) onChanged;

  const CustomRadioButton({
    super.key,
    required this.text,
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black,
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
