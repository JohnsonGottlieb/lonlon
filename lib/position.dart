import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Importer Firestore
import 'package:lonlon/question.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  // Fonction pour obtenir la permission et récupérer la position
  Future<void> _requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Active la localisation dans les paramètres.")),
      );
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("La permission de localisation est requise.")),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Active la localisation dans les paramètres.")),
      );
      return;
    }

    // Si on a la permission, récupérer la position actuelle de l'utilisateur
    if (!mounted) return;

    // Définir les paramètres pour Android et iOS
    LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 100, // Filtre de distance (en mètres)
    );

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: locationSettings,
    );
    _saveLocationToFirestore(position.latitude, position.longitude);  // Sauvegarder la position

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileQuestionsScreen()),
    );
  }

  // Fonction pour enregistrer la position dans Firestore
  Future<void> _saveLocationToFirestore(double latitude, double longitude) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Sauvegarder la position dans Firestore sous l'utilisateur actuel
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'location': GeoPoint(latitude, longitude),  // GeoPoint pour stocker la position
        }, SetOptions(merge: true));
        debugPrint("Position sauvegardée dans Firestore");
      }
    } catch (e) {
      debugPrint("Erreur lors de l'enregistrement de la position : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const customColor = Color(0xFFB75C69); // 🎨 Couleur personnalisée

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: const BoxDecoration(
                      color: customColor, // 🎨 Couleur du cercle
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on,
                      size: 80,
                      color: Colors.white, // ✅ Icône blanche
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    "Partages ta position",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Cela nous permet de t’indiquer les personnes autour de toi. "
                        "Nous ne partageons jamais une localisation exacte.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _requestLocationPermission,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: customColor, // 🎨 Couleur du bouton
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        "Suivant",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileQuestionsScreen(),
                    ),
                  );
                },
                child: const Text(
                  "Passer",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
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

// 👇 Fonction principale pour lancer l'application avec LocationScreen
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Location Demo',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const LocationScreen(),
    );
  }
}
