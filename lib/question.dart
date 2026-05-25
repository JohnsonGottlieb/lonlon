import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Importer Firestore
import 'package:lonlon/photos.dart';
import 'orientation_sexuelle.dart'; // <-- Page du questionnaire
// <-- Page pour choisir les photos

class ProfileQuestionsScreen extends StatelessWidget {
  const ProfileQuestionsScreen({super.key});

  void navigateToSurvey(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SurveyPageOrientation()),
    );
  }

  void navigateToChoosePhotos(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChoosePhotosScreen()),
    );
  }

  // Fonction pour enregistrer les informations de profil dans Firestore
  Future<void> _saveProfileDataToFirestore(String gender, String sexualOrientation) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Créer un document pour l'utilisateur si ce n'est pas déjà fait
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'gender': gender,
          'sexual_orientation': sexualOrientation,
          'created_at': FieldValue.serverTimestamp(), // Timestamp de création
        }, SetOptions(merge: true)); // merge permet de ne pas écraser les données existantes
        debugPrint("Données du profil sauvegardées dans Firestore");
      }
    } catch (e) {
      debugPrint("Erreur lors de l'enregistrement des données : $e");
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
              navigateToSurvey(context);
            },
            child: const Text(
              'Passer',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Image.network(
              'https://img.freepik.com/free-vector/couple-concept-illustration_114360-2696.jpg?t=st=1714155002~exp=1714158602~hmac=cc3f6a5c4d89116ad72620ea5cc3a6f7a4ed1219fdf04b5ecf7c8b3ef84d4cb1&w=826',
              height: 250,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 30),
            const Text(
              'Réponds à quelques petites questions pour remplir ton profil',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Text(
              'Laisses les autres découvrir qui tu es vraiment :)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                navigateToSurvey(context);
                // Exemple de sauvegarde de données après avoir répondu au questionnaire
                _saveProfileDataToFirestore('Homme', 'Hétérosexuel');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB04C5A),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Commencer',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white, // Texte du bouton en blanc
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                navigateToChoosePhotos(context);
              },
              child: const Text(
                'Pas maintenant',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
