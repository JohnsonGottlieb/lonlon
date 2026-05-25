import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lonlon/personnalite.dart';

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  InterestsScreenState createState() => InterestsScreenState();
}

class InterestsScreenState extends State<InterestsScreen> {
  final TextEditingController _controller = TextEditingController();
  List<String> interests = [
    '#écouterdelamusique',
    '#partirenweek-end',
    '#relaxation',
    '#sport',
    '#foot',
    '#pizza',
    '#amitié',
    '#rire',
    '#mer',
  ];
  List<String> filteredInterests = [];
  List<String> selectedInterests = [];

  @override
  void initState() {
    super.initState();
    filteredInterests = interests;
  }

  void _filterInterests(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredInterests = interests;
      } else {
        filteredInterests = interests
            .where((interest) =>
            interest.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (selectedInterests.contains(interest)) {
        selectedInterests.remove(interest);
      } else {
        selectedInterests.add(interest);
      }
    });
  }

  void goToNextPage() async {
    if (selectedInterests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner au moins un centre d'intérêt."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Enregistrer les centres d'intérêt sélectionnés dans Firestore
    String userId = 'user_id';  // Remplacez 'user_id' par l'ID utilisateur réel
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'interests': selectedInterests,
    });

    // Naviguer vers la page suivante
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AboutYouScreen()),
    );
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutYouScreen()),
              );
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Quels sont tes centres\nd’intérêt ?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              onChanged: _filterInterests,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, size: 30),
                hintText: 'Rechercher',
                hintStyle: const TextStyle(color: Colors.black45),
                filled: true,
                fillColor: Colors.grey[300],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: filteredInterests.map((interest) {
                final isSelected = selectedInterests.contains(interest);
                return ChoiceChip(
                  label: Text(
                    interest,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: Colors.black,
                  backgroundColor: Colors.grey[300],
                  onSelected: (_) => _toggleInterest(interest),
                );
              }).toList(),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FloatingActionButton(
                  heroTag: 'back',
                  backgroundColor: Colors.black,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                FloatingActionButton(
                  heroTag: 'next',
                  backgroundColor: Colors.black,
                  onPressed: goToNextPage,
                  child: const Icon(Icons.arrow_forward, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
