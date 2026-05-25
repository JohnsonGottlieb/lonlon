import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lonlon/prenom.dart'; // Assure-toi que ce fichier existe

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // 🔥 Initialisation Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lônlon',
      theme: ThemeData(
        primarySwatch: Colors.red,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const WelcomeRulesScreen(),
    );
  }
}

class WelcomeRulesScreen extends StatelessWidget {
  const WelcomeRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Bienvenue sur lônlon !",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                "Voici quelques règles : merci de bien\nvouloir les respecter pour une\nexpérience au top.",
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            ruleText(
              title: "Sois toi-même.",
              description:
              "Assures toi que tes photos, ton âge  et ta bio sont fidèles à toi-même.",
            ),
            const SizedBox(height: 20),
            ruleText(
              title: "Ta sécurité avant tout.",
              description:
              "Ne partages pas tes informations personnelles trop vite.",
            ),
            const SizedBox(height: 20),
            ruleText(
              title: "Sois bienveillant.",
              description:
              "Traites les autres membres avec respect, exactement comme tu aimerais être traité(e).",
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  // Enregistrer dans Firestore que l'utilisateur a accepté les règles
                  await FirebaseFirestore.instance.collection('users').add({
                    'rulesAccepted': true,
                    'timestamp': FieldValue.serverTimestamp(),
                  });

                  // Naviguer vers l'écran suivant (EnterNameScreen)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EnterNameScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFA44C5F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "J’accepte",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget ruleText({required String title, required String description}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "$title\n",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          TextSpan(
            text: description,
            style: TextStyle(fontSize: 16, color: Colors.black),
          ),
        ],
      ),
    );
  }
}
