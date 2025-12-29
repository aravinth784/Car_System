import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'car_list_screen.dart'; // Import your dashboard screen

class AddCarScreen extends StatefulWidget {
  const AddCarScreen({super.key});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  final _nameController = TextEditingController();
  final _plateController = TextEditingController();
  bool _loading = false;

  void _saveCarDetails() async {
    // 1. Start loading state
    setState(() => _loading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    final uid = user.uid;
    final carId = "car_${uid.substring(0, 5)}_${DateTime.now().millisecondsSinceEpoch}";

    try {
      // 2. Add Car Data to Firestore
      await FirebaseFirestore.instance.collection('cars').doc(carId).set({
        'carId': carId,
        'carName': _nameController.text.trim(),
        'numberPlate': _plateController.text.trim(),
        'lastTemp': 0.0,
        'lastLat': 0.0,
        'lastLng': 0.0,
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      // 3. Link Car to User Profile
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'assignedCarId': carId,
        'hasSetupCar': true,
      });

      // 4. REDIRECT TO DASHBOARD
      if (mounted) {
        setState(() => _loading = false);

        // pushReplacement prevents the user from going back to the setup screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CarListScreen()),
        );
      }
    } catch (e) {
      // 5. Handle Errors
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Setup Your Car")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Car Name (e.g. My SUV)")
            ),
            TextField(
                controller: _plateController,
                decoration: const InputDecoration(labelText: "Plate Number")
            ),
            const SizedBox(height: 30),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                onPressed: _saveCarDetails,
                child: const Text("Save & Start Tracking")
            ),
          ],
        ),
      ),
    );
  }
}