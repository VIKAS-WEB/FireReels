import 'dart:ui';
import 'package:fire_reels/features/reels/presentation/pages/ProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:fire_reels/features/reels/presentation/pages/reels_screen.dart';


class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  
  // Walkie-Talkie (Notifier) video pause karne ke liye
  final ValueNotifier<int> _tabNotifier = ValueNotifier<int>(0);

  @override
  void dispose() {
    _tabNotifier.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sirf aapki 3 original screens hain yahan
    final List<Widget> screens = [
      ReelsScreen(tabNotifier: _tabNotifier), // Index 0: Fire Reels
      const Center(child: Text("Rewards Section", style: TextStyle(color: Colors.white, fontSize: 18))), // Index 1: Rewards
      const ProfileScreen(), // Index 2: Profile
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          _buildStickyNavBar(),
        ],
      ),
    );
  }

  Widget _buildStickyNavBar() {
    return Positioned(
      bottom: 30, left: 20, right: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 75,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.local_fire_department, 0), // Fire/Reels Tab
                _buildNavItem(Icons.card_giftcard, 1),         // Rewards Tab
                _buildNavItem(Icons.person_outline, 2),        // Profile Tab
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    bool isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = index);
        _tabNotifier.value = index; // Tab change hote hi Reel ko pause ka signal
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: [Colors.orange, Colors.red, Colors.deepPurple])
              : null,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Icon(icon, color: isSelected ? Colors.white : Colors.white60, size: isSelected ? 28 : 26),
      ),
    );
  }
}