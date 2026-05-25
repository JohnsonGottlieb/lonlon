import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lonlon/profil.dart'; // Import de l'écran suivant

class GenreIdentificationScreen extends StatefulWidget {
  const GenreIdentificationScreen({super.key});

  @override
  State<GenreIdentificationScreen> createState() => _GenreIdentificationScreenState();
}

class _GenreIdentificationScreenState extends State<GenreIdentificationScreen> {
  String? selectedGender;

  // Méthode pour sélectionner le genre
  void selectGender(String gender) {
    setState(() {
      selectedGender = gender;
    });
  }

  // Méthode pour enregistrer le genre dans Firestore
  Future<void> _saveGenderToFirestore(String gender) async {
    try {
      // Obtenez l'utilisateur actuel
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // Enregistrer le genre dans Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'gender': gender,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de l\'enregistrement dans Firestore: $e');
      }
    }
  }

  // Méthode pour passer à l'écran suivant après avoir sélectionné le genre
  void goToNextScreen() {
    if (selectedGender != null) {
      // Sauvegarder le genre dans Firestore
      _saveGenderToFirestore(selectedGender!);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileSelectionScreen(),
        ),
      );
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
              padding: const EdgeInsets.only(top: 50.0),
              child: Column(
                children: [
                  const Text(
                    "À quel genre tu t’identifies ?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 50),
                  CustomButton(
                    text: 'Femme',
                    isSelected: selectedGender == 'Femme',
                    onTap: () => selectGender('Femme'),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    text: 'Homme',
                    isSelected: selectedGender == 'Homme',
                    onTap: () => selectGender('Homme'),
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
                  onPressed: selectedGender != null ? goToNextScreen : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selectedGender != null ? Colors.redAccent : Colors.grey[300],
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

class CustomButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const CustomButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 50,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.redAccent : Colors.grey[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 18,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}
