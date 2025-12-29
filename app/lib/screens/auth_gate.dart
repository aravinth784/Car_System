import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'car_list_screen.dart';
import 'add_car.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // 1. Check if logged in
        if (!authSnapshot.hasData) return  LoginScreen();

        // 2. Check if car is setup using a FutureBuilder
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(authSnapshot.data!.uid)
              .get(),
          builder: (context, userDocSnapshot) {
            if (userDocSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            final data = userDocSnapshot.data?.data() as Map<String, dynamic>?;

            // If car is not setup, show Add Car Screen
            if (data == null || data['hasSetupCar'] == false) {
              return const AddCarScreen();
            }

            // If car is setup, show main Dashboard
            return const CarListScreen();
          },
        );
      },
    );
  }
}