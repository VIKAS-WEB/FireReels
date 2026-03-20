import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import your screens correctly
import 'package:fire_reels/features/reels/presentation/pages/LoginScreen.dart';
import 'package:fire_reels/features/reels/presentation/pages/MainNavigationScreen.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    // 1. Premium Logo Animation Setup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();

    // 2. Auth Check Logic start karna
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Animation ko poora hone ka time dete hain (3 seconds)
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Firebase se current user check karte hain
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // ✅ Agar user login hai, toh Main Navigation (Home) par bhejo
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else {
      // ✅ Agar login nahi hai, toh seedha Login Screen par bhejo
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark mode aesthetic
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ek cool sa gradient fire icon
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.orange, Colors.red, Colors.deepPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: const Icon(
                  Icons.local_fire_department, 
                  size: 120,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "FIRE REELS",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}