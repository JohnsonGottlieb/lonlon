import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'acceuil.dart';

class ChoosePhotosScreen extends StatefulWidget {
  const ChoosePhotosScreen({super.key});

  @override
  ChoosePhotosScreenState createState() => ChoosePhotosScreenState();
}

class ChoosePhotosScreenState extends State<ChoosePhotosScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<File?> _images = [null, null];

  final String userId = 'user_id'; // 🔐 Remplace par FirebaseAuth.instance.currentUser!.uid si besoin

  Future<void> _pickImage(int index) async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _images[index] = File(pickedFile.path);
      });
    }
  }

  Future<List<String>> _uploadImagesAndGetUrls() async {
    List<String> downloadUrls = [];
    for (int i = 0; i < _images.length; i++) {
      final image = _images[i];
      if (image != null) {
        String fileName = 'users/$userId/photo_$i.jpg';
        UploadTask uploadTask = FirebaseStorage.instance.ref(fileName).putFile(image);
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }
    }
    return downloadUrls;
  }

  Future<void> _savePhotosToFirestore(List<String> urls) async {
    await FirebaseFirestore.instance.collection('users').doc(userId).set({
      'photos': urls,
      'profile_picture_url': urls.first, // on définit la première comme principale
    }, SetOptions(merge: true));
  }

  void _onAddPhotos() async {
    int selectedPhotos = _images.where((img) => img != null).length;
    if (selectedPhotos >= 2) {
      try {
        List<String> urls = await _uploadImagesAndGetUrls(); // 🔼 Upload
        await _savePhotosToFirestore(urls); // 📝 Firestore
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l’envoi des photos : $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoute au moins 2 photos pour continuer.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Text(
              'Choisis tes photos',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Ajoute au moins 2 photos pour commencer',
              style: TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (index) {
                return GestureDetector(
                  onTap: () => _pickImage(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 120,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _images[index] != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(_images[index]!, fit: BoxFit.cover),
                    )
                        : Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.camera_alt, size: 40, color: Colors.black54),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(4),
                            child: const Icon(Icons.add, size: 20, color: Colors.black),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onAddPhotos,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB74C5C),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Ajouter photos',
                    style: TextStyle(fontSize: 18, color: Colors.white),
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
