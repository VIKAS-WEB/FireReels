import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fire_reels/features/reels/presentation/pages/LoginScreen.dart'; // Sahi path check karein

class SuccessSignUpWidget extends StatelessWidget {
  const SuccessSignUpWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold( // Ab ye ek poora naya page hai
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Animated Icon
            TweenAnimationBuilder(
              duration: const Duration(milliseconds: 800),
              tween: Tween<double>(begin: 0, end: 1),
              curve: Curves.elasticOut,
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: value,
                  child: const Icon(Icons.check_circle, color: Colors.green, size: 130),
                );
              },
            ),
            const SizedBox(height: 30),
            const Text(
              "Account Created!",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 15),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 50),
              child: Text(
                "Your registration was successful. Please login to start using the app.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
              ),
            ),
            const SizedBox(height: 60),
            
            // 2. Action Button: Manual Redirect to Login
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(colors: [Colors.orange, Colors.red]),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    onPressed: () async {
                      // --- IMPORTANT: User ko SignOut karna zaroori hai ---
                      // Kyunki Firebase signup ke baad auto-login kar deta hai, 
                      // isliye hum SignOut karenge taaki Login screen par redirection safe ho.
                      await FirebaseAuth.instance.signOut();
                      
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (route) => false, // Purani saari history clear
                        );
                      }
                    },
                    child: const Text(
                      "GO TO LOGIN",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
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